# Staging — mirrors production, slightly smaller VMs.
rg_data = {
  "my-rg-staging" = "centralindia"
}

vnet_data = {
  "my-vnet-staging" = {
    rg_name       = "my-rg-staging"
    location      = "centralindia"
    address_space = ["10.0.0.0/16"]
  }
}

subnet_data = {
  "app-sub" = {
    rg_name          = "my-rg-staging"
    vnet_name        = "my-vnet-staging"
    address_prefixes = ["10.0.1.0/24"]
  }
  "AzureBastionSubnet" = {
    rg_name          = "my-rg-staging"
    vnet_name        = "my-vnet-staging"
    address_prefixes = ["10.0.2.0/27"]
  }
}

nsg_data = {
  "app-nsg" = {
    location          = "centralindia"
    rg_name           = "my-rg-staging"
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
    rg_name        = "my-rg-staging"
    location       = "centralindia"
    subnet_id      = "app-sub"
    vm_size        = "Standard_B2s"
    admin_username = "adminuser"
    admin_password = "REPLACE_ME_STRONG_PASSWORD"
  }
  "vm2" = {
    rg_name        = "my-rg-staging"
    location       = "centralindia"
    subnet_id      = "app-sub"
    vm_size        = "Standard_B2s"
    admin_username = "adminuser"
    admin_password = "REPLACE_ME_STRONG_PASSWORD"
  }
}

lb_data = {
  "main-lb" = {
    rg_name  = "my-rg-staging"
    location = "centralindia"
  }
}

peering_data = {}
