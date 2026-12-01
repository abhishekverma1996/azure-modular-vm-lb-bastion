# ---- Data maps (har module ki apni shape) ----

variable "rg_data" {
  description = "Map of resource group name -> location"
  type        = map(string)
}

variable "vnet_data" {
  description = "Map of vnet name -> {rg_name, location, address_space}"
  type = map(object({
    rg_name       = string
    location      = string
    address_space = list(string)
  }))
}

variable "subnet_data" {
  description = "Map of subnet name -> {rg_name, vnet_name, address_prefixes}"
  type = map(object({
    rg_name          = string
    vnet_name        = string
    address_prefixes = list(string)
  }))
}

variable "nsg_data" {
  description = "NSG rules map — dynamic block se rules bante hain"
  type = map(object({
    location          = string
    rg_name           = string
    target_subnet_key = string
    rules = list(object({
      name                       = string
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      source_port_range          = string
      destination_port_range     = string
      source_address_prefix      = string
      destination_address_prefix = string
    }))
  }))
}

variable "vm_data" {
  description = "VM map — NOTE: map-level sensitive flag hata diya hai taaki for_each chale (dekho modules/vm/variables.tf comment)"
  type = map(object({
    rg_name        = string
    location       = string
    subnet_id      = string
    vm_size        = string
    admin_username = string
    admin_password = string
  }))
}

variable "lb_data" {
  description = "Load balancer config"
  type = map(object({
    rg_name  = string
    location = string
  }))
}

variable "peering_data" {
  description = "Optional VNet peering map (empty = disabled)"
  type = map(object({
    vnet_name      = string
    rg_name        = string
    remote_vnet_id = string
  }))
  default = {}
}
