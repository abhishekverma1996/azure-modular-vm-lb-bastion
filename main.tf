# =============================================================================
# ROOT MODULE (Parent)
# Flow: RG -> VNet -> Subnets -> NSG -> VMs -> LB -> Bastion (+ optional peering)
#
# Har `module` block ek CHILD module ko call karta hai. Child apni saari
# resources khud banata hai; root sirf data pass karta hai aur order fix karta
# hai. Isi ko "Parent-Child module pattern" kehte hain.
# =============================================================================

# 1. Resource Group — sabse pehle zameen chahiye
module "rg" {
  source  = "./modules/rg"
  rg_data = var.rg_data
}

# 2. VNet — network ka backbone
module "vnet" {
  source    = "./modules/vnet"
  vnet_data = var.vnet_data
  # Explicit depends_on: order interview mein explain karne ke liye clear ho.
  # (Terraform implicit references se bhi order samajh leta hai, lekin yahan
  #  strings se pass ho raha hai, isliye explicit dependency safe hai.)
  depends_on = [module.rg]
}

# 3. Subnets — VNet ke andar chhote segments
module "subnet" {
  source      = "./modules/subnet"
  subnet_data = var.subnet_data
  depends_on  = [module.vnet]
}

# 4. NSG — app-sub par security rules lagata hai
module "nsg" {
  source         = "./modules/nsg"
  nsg_data       = var.nsg_data
  subnet_ids_map = module.subnet.subnet_map
  depends_on     = [module.subnet]
}

# 5. Linux VMs — app-sub mein 2 VMs
#    Root yahan var.vm_data me actual subnet_id inject kar raha hai
#    (kyunki module ko ID chahiye, naam nahi).
module "vm" {
  source = "./modules/vm"
  vm_data = {
    for k, v in var.vm_data : k => merge(v, {
      subnet_id = module.subnet.subnet_map["app-sub"].id
    })
  }
  depends_on = [module.subnet, module.nsg]
}

# 6. Load Balancer — public IP + backend pool (vm1, vm2) + HTTP probe/rule
module "lb" {
  source      = "./modules/lb"
  lb_name     = "main-lb"
  rg_name     = var.lb_data["main-lb"].rg_name
  location    = var.lb_data["main-lb"].location
  nic_ids_map = module.vm.nic_ids
  depends_on  = [module.vm]
}

# 7. Bastion — secure RDP/SSH jump host (public IP ke saath)
module "bastion" {
  source            = "./modules/bastion"
  rg_name           = module.rg.name
  location          = module.rg.location
  bastion_subnet_id = module.subnet.subnet_map["AzureBastionSubnet"].id
  depends_on        = [module.rg, module.subnet]
}

# 8. VNet Peering (optional) — empty peering_data = koi peering nahi.
#    Do VNets jodne ke liye peering_data me entries daalo.
module "vnet_peering" {
  source       = "./modules/vnet_peering"
  peering_data = var.peering_data
  depends_on   = [module.vnet]
}
