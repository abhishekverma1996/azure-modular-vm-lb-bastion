output "vnet_name" {
  value = keys(var.vnet_data)[0]
}

output "vnet_ids" {
  value = { for k, v in azurerm_virtual_network.vnet : k => v.id }
}
