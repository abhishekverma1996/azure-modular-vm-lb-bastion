variable "nsg_data" {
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

variable "subnet_ids_map" {
  type = map(object({
    id   = string
    name = string
  }))
}
