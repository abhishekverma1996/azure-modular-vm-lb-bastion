# NSG module — dynamic block se rules list se bante hain.
resource "azurerm_network_security_group" "nsg" {
  for_each            = var.nsg_data
  name                = each.key
  location            = each.value.location
  resource_group_name = each.value.rg_name

  dynamic "security_rule" {
    for_each = each.value.rules
    content {
      name                       = security_rule.value.name
      priority                   = security_rule.value.priority
      direction                  = security_rule.value.direction
      access                     = security_rule.value.access
      protocol                   = security_rule.value.protocol
      source_port_range          = security_rule.value.source_port_range
      destination_port_range     = security_rule.value.destination_port_range
      source_address_prefix      = security_rule.value.source_address_prefix
      destination_address_prefix = security_rule.value.destination_address_prefix
    }
  }
}

# NSG ko subnet se jodna:
resource "azurerm_subnet_network_security_group_association" "assoc" {
  for_each                  = var.nsg_data
  subnet_id                 = var.subnet_ids_map[each.value.target_subnet_key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}
