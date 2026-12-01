# VNet Peering module — optional, do VNets jodne ke liye.
resource "azurerm_virtual_network_peering" "peering" {
  for_each                  = var.peering_data
  name                      = "peer-${each.key}"
  resource_group_name       = each.value.rg_name
  virtual_network_name      = each.value.vnet_name
  remote_virtual_network_id = each.value.remote_vnet_id

  allow_virtual_network_access = true
  allow_forwarded_traffic      = true
}
