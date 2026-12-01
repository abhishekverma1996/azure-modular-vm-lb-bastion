variable "subnet_data" {
  type = map(object({
    rg_name          = string
    vnet_name        = string
    address_prefixes = list(string)
  }))
}
