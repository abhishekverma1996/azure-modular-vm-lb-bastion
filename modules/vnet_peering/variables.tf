variable "peering_data" {
  type = map(object({
    vnet_name      = string
    rg_name        = string
    remote_vnet_id = string
  }))
  default = {}
}
