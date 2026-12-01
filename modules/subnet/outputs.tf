# subnet_map — NSG/VM modules ko subnet IDs chahiye hoti hain.
output "subnet_map" {
  value = {
    for k, v in azurerm_subnet.subnet : k => {
      id   = v.id
      name = v.name
    }
  }
}
