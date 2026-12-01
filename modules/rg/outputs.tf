output "name" {
  description = "First RG name (single RG demo)"
  value       = keys(var.rg_data)[0]
}

output "location" {
  value = values(var.rg_data)[0]
}
