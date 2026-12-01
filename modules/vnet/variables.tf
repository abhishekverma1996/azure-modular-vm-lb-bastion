variable "vnet_data" {
  type = map(object({
    rg_name       = string
    location      = string
    address_space = list(string)
  }))
}
