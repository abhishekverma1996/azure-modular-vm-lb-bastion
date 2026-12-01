# Root outputs — important info `terraform output` se milti hai.
output "resource_group_name" {
  description = "RG name"
  value       = module.rg.name
}

output "vnet_name" {
  description = "VNet name"
  value       = module.vnet.vnet_name
}

output "subnet_map" {
  description = "Subnets (id per name)"
  value       = module.subnet.subnet_map
}

output "vm_ids" {
  description = "All VM resource IDs"
  value       = module.vm.vm_ids
}

output "load_balancer_public_ip" {
  description = "LB frontend public IP"
  value       = module.lb.lb_public_ip
}

output "load_balancer_id" {
  value = module.lb.lb_id
}

output "bastion_host_id" {
  value = module.bastion.bastion_id
}
