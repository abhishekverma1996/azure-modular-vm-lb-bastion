# Resource Group module — map se multiple RGs bana sakte ho.
resource "azurerm_resource_group" "rg" {
  for_each = var.rg_data
  name     = each.key
  location = each.value
}
