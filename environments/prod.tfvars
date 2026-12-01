# Production — larger VMs, protected environment (requires reviewers).
rg_data = {
  "my-rg-prod" = "centralindia"
}

vnet_data = {
  "my-vnet-prod" = {
    rg_name       = "my-rg-prod"
    location      = "centralindia"
    address_space = ["10.0.0.0/16"]
  }
}

subnet_data = {
  "app-sub" = {
    rg_name          = "my-rg-prod"
    vnet_name        = "my-vnet-prod"
    address_prefixes = ["10.0.1.0/24"]
  }
  "AzureBastionSubnet" = {
    rg_name          = "my-rg-prod"
    vnet_name        = "my-vnet-prod"
    address_prefixes = ["10.0.2.0/27"]
  }
}

nsg_data = {
  "app-nsg" = {
    location          = "centralindia"
    rg_name           = "my-rg-prod"
    target_subnet_key = "app-sub"
    rules = [
      {
        name                       = "Allow-SSH"
        priority                   = 1001
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      },
      {
        name                       = "Allow-HTTP"
        priority                   = 1002
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
    ]
  }
}

vm_data = {
  "vm1" = {
    rg_name        = "my-rg-prod"
    location       = "centralindia"
    subnet_id      = "app-sub"
    vm_size        = "Standard_D2s_v3"
    admin_username = "adminuser"
    admin_password = "REPLACE_ME_STRONG_PASSWORD"
  }
  "vm2" = {
    rg_name        = "my-rg-prod"
    location       = "centralindia"
    subnet_id      = "app-sub"
    vm_size        = "Standard_D2s_v3"
    admin_username = "adminuser"
    admin_password = "REPLACE_ME_STRONG_PASSWORD"
  }
}

lb_data = {
  "main-lb" = {
    rg_name  = "my-rg-prod"
    location = "centralindia"
  }
}

peering_data = {}
