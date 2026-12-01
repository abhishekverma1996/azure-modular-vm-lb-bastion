output "nic_ids" {
  description = "Map of NIC IDs (LB backend ko chahiye)"
  value = {
    for k, v in azurerm_network_interface.nic : k => v.id
  }
}

output "vm_ids" {
  value = {
    for k, v in azurerm_linux_virtual_machine.vm : k => v.id
  }
}

output "vm_public_ip" {
  value = try(azurerm_public_ip.vm_pip["vm1"].ip_address, null)
}
