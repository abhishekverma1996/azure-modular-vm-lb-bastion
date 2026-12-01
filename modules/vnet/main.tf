# VNet module
resource "azurerm_virtual_network" "vnet" {
  for_each            = var.vnet_data
  name                = each.key
  resource_group_name = each.value.rg_name
  location            = each.value.location
  address_space       = each.value.address_space
}
