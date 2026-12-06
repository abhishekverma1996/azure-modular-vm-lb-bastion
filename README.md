# Azure Modular VM + LB + Bastion

> A **modular Terraform** reference deployment that provisions a classic Azure
> networking stack — Resource Group, VNet, Subnets, NSG, two Linux VMs, a
> public Load Balancer, and a Bastion Host — using reusable **parent-child
> modules**, with a security-minded CI/CD pipeline built on OIDC.

[![Terraform](https://img.shields.io/badge/terraform-1.9+-844FBA?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure](https://img.shields.io/badge/azure-azurerm_4.x-0078D4?logo=microsoftazure&logoColor=white)](https://registry.terraform.io/providers/hashicorp/azurerm/latest)
[![License: MIT](https://img.shields.io/badge/license-MIT-yellow.svg)](LICENSE)

---

## 1. What this project is

This repository demonstrates how to design **modular infrastructure as code**
for Azure. Instead of one large `main.tf` that creates every resource, the
stack is split into small, reusable **child modules** that a single root
(**parent**) module calls in order.

The result is a complete, explainable, three-tier-style networking demo:

- A **Resource Group** to hold everything
- A **VNet** with two subnets (application + Bastion)
- An **NSG** with inbound rules, attached to the application subnet
- **Two Linux VMs** (one with a public IP for demo access) behind a load balancer
- A **public Load Balancer** (Standard SKU) routing port 80 to both VMs
- A **Bastion Host** for secure RDP/SSH access
- An optional **VNet Peering** module ready to connect additional VNets

---

## 2. Architecture

```
                    ┌─────────────────────────────┐
                    │   Resource Group (my-rg)     │
                    └─────────────┬───────────────┘
                                  │
                    ┌─────────────▼───────────────┐
                    │   VNet (my-vnet)            │
                    │   10.0.0.0/16              │
                    └─────────────┬───────────────┘
                                  │
          ┌───────────────────────┼───────────────────────┐
          │                       │                       │
   ┌──────▼───────┐       ┌───────▼─────────┐       ┌──────▼─────────┐
   │ app-sub      │       │ AzureBastion-   │       │ (future spoke) │
   │ 10.0.1.0/24 │       │ Subnet          │       │  (peering)     │
   │              │       │ 10.0.2.0/27   │       └─────────────────┘
   └──────┬───────┘       └─────────────────┘
          │
   ┌──────▼───────┐
   │ NSG (app-nsg)│   Rules: Allow-SSH (22), Allow-HTTP (80)
   │  attached to  │
   │   app-sub     │
   └──────┬───────┘
          │
   ┌──────▼───────────────┐
   │ vm1 (Linux, Pub IP)  │─────────┐
   │ vm2 (Linux)          │─────────┤
   └──────┬───────────────┘         │
          │                         │
   ┌──────▼───────────────┐   ┌─────▼───────────────┐
   │ Load Balancer         │   │ Bastion Host         │
   │ (main-lb)             │   │ (secure jump host)   │
   │ Public IP + backend   │   └─────────────────────┘
   │ pool (vm1, vm2)       │
   └───────────────────────┘
```

**Module call flow (root `main.tf`):**

```
module.rg → module.vnet → module.subnet ──► module.nsg (uses subnet_map)
                          │                  │
                          └──► module.vm (injects subnet_id from subnet_map)
                                     │
                                     └──► module.lb (uses vm nic_ids)
                          └──► module.bastion (uses AzureBastionSubnet)
                          └──► module.vnet_peering (optional)
```

**Mermaid — same flow, rendered interactively:**

```mermaid
graph TD
    A[module.rg] --> B[module.vnet]
    B --> C[module.subnet]
    C --> D[module.nsg]
    C --> E[module.vm]
    E --> F[module.lb]
    C --> G[module.bastion]
    C --> H[module.vnet_peering]
    D --> E
```

---

## 3. What was used, and why

| # | Module | Resources it creates | Why it's here |
|---|---|---|---|
| 1 | `modules/rg` | Resource Group | Logical container; everything lives inside it |
| 2 | `modules/vnet` | Virtual Network | Isolated address space (`10.0.0.0/16`) |
| 3 | `modules/subnet` | Subnets (app-sub, AzureBastionSubnet) | Segmentation — app traffic vs Bastion management traffic |
| 4 | `modules/nsg` | Network Security Group + subnet association | Inbound firewall rules; `dynamic` block builds rules from a list |
| 5 | `modules/vm` | Public IP (vm1), NICs, Linux VMs | The workloads; NICs feed the LB backend pool |
| 6 | `modules/lb` | Public IP, Load Balancer, backend pool, probe, rule | Scale-out: port 80 spread across vm1/vm2 with HTTP health probe |
| 7 | `modules/bastion` | Public IP, Bastion Host | Secure RDP/SSH without exposing VMs directly to the internet |
| 8 | `modules/vnet_peering` | VNet Peering | Optional — connect another VNet when needed |

### Why modules (parent-child)?

- **Child modules** are reusable "moulds" — you write a resource definition once
  and call it from anywhere.
- The **parent** (root `main.tf`) calls each child, passes it data, and fixes
  the order with `depends_on`.
- Benefits: no copy-paste, short readable code, single place to change a
  resource, and a clean mental model to explain in interviews.

### Terraform constructs used (and why)

| Construct | What it does | Why it's used here |
|---|---|---|
| `for_each` + map | Iterates over a key→value map, creating one resource per entry | One module can create N resources (e.g. all subnets) from a single variable |
| `dynamic "security_rule"` | Builds nested blocks from a list | NSG rules are data, not copy-pasted blocks |
| Implicit dependency | Terraform sees a resource reference and orders automatically | e.g. VM module uses subnet output → subnet is created first |
| Explicit `depends_on` | Forces an order Terraform might not infer | Used when values pass through as strings, making the dependency non-obvious |
| `data` block | Reads existing state/info, creates nothing | e.g. `data "azurerm_client_config"` to fetch subscription/tenant IDs |
| `output` block | Exposes values from a module to its parent | e.g. `module.vm` returns NIC IDs for the LB to consume |
| `terraform.tfvars.example` | Sample values file; real `*.tfvars` is git-ignored | Keeps secrets out of the repository |

> **Note on `sensitive`:** this repo deliberately does **not** mark the whole
> `vm_data` map `sensitive`, because Terraform forbids using sensitive values as
> `for_each` keys (they would leak as resource-instance names). For a demo the
> password comes from `terraform.tfvars`. In production, read passwords from
> **Key Vault** or `random_password` and pass them through a dedicated
> `sensitive` variable.

---

## 4. Repository layout

```
.
├── main.tf                  # root (parent) module — calls all child modules
├── variables.tf             # input variable definitions
├── outputs.tf               # root outputs (RG, VNet, VMs, LB IP, Bastion)
├── provider.tf              # azurerm 4.x + Azure Storage remote backend
├── terraform.tfvars.example # sample values (copy → terraform.tfvars)
├── environments/
│   ├── dev.tfvars           # per-environment config (same code, different values)
│   ├── staging.tfvars
│   └── prod.tfvars
├── modules/
│   ├── rg/
│   ├── vnet/
│   ├── subnet/
│   ├── nsg/
│   ├── vm/
│   ├── lb/
│   ├── bastion/
│   └── vnet_peering/
├── scripts/
│   ├── bootstrap-remote-state.sh   # creates Azure Storage for tfstate
│   └── oidc-setup.sh               # OIDC federated credentials for GitHub Actions
├── .github/workflows/
│   ├── infra-plan.yml              # runs on every PR
│   └── infra-apply.yml             # manual, environment-protected apply
├── Makefile
└── README.md
```

---

## 5. CI/CD — how and why

| Workflow | Triggers | What it does |
|---|---|---|
| `infra-plan.yml` | Every pull request touching infra | OIDC login → `terraform fmt` → `terraform validate` → `tflint` → `checkov` (SARIF → Code scanning) → `terraform plan` → posts a summary comment on the PR |
| `infra-apply.yml` | Manual `workflow_dispatch` (dev/staging/prod) | Applies the selected environment using its own `environments/<env>.tfvars` and an isolated state key (`vm-lb-bastion-<env>.tfstate`); each environment can be protected with required reviewers |

### Why this design

- **OIDC login** — GitHub Actions authenticates to Azure via federated identity,
  so **no Azure credentials are stored in the repository**.
- **Plan-on-PR** — every change is reviewed before it touches infrastructure;
  the plan comment makes the impact visible.
- **Security gates** — `tflint` (style/best practices) and `checkov`
  (misconfiguration scanner) run before the plan; Checkov's SARIF uploads to
  GitHub Code scanning.
- **Protected apply** — `staging`/`prod` environments require approval, so a
  stray merge cannot deploy to production.

---

## 6. Security & known trade-offs

These are **deliberate demo choices** — call them out honestly in an interview:

| Item | Demo state | Production recommendation |
|---|---|---|
| NSG SSH rule | Open from `*` | Lock to specific source IP ranges |
| VM auth | Password (`disable_password_authentication = false`) | SSH keys + managed identity |
| vm1 | Public IP for demo access | Private; reach everything via Bastion/LB |
| Secrets | In `terraform.tfvars` (git-ignored) | Key Vault / `random_password` + dedicated `sensitive` variable |
| Remote state | Azure Storage backend | Add state locking (default with the backend) |

---

## 7. Quickstart

### Prerequisites

- Terraform ≥ 1.5, Azure CLI, a GitHub account.

### Local run (no CI)

```bash
# 1. Copy sample vars and fill in real values
cp terraform.tfvars.example terraform.tfvars

# 2. Init + plan + apply
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

### Full GitOps path

```bash
# 1. Push this repo to GitHub
git remote add origin https://github.com/abhishekverma1996/azure-modular-vm-lb-bastion.git
git push -u origin main

# 2. Create the remote-state Storage Account
./scripts/bootstrap-remote-state.sh <rg> <location> <storage-account>

# 3. Create OIDC federated credentials
./scripts/oidc-setup.sh <github-owner> <github-repo>

# 4. Store the printed values as GitHub Actions repository secrets:
#    AZURE_CLIENT_ID, AZURE_TENANT_ID, AZURE_SUBSCRIPTION_ID
#    TF_STATE_STORAGE_ACCOUNT, TF_STATE_CONTAINER, TF_STATE_ACCESS_KEY

# 5. Open a PR → the plan workflow runs → merge → dispatch the apply workflow.
```

---

## Author

**Abhishek Verma** — DevOps & SRE (Azure · Kubernetes · Terraform)
