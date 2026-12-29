output "resource_groups" {
  description = "Landing zone resource groups"
  value       = module.networking.resource_group_names
}

output "virtual_network_ids" {
  description = "Landing zone virtual network IDs"
  value       = module.networking.vnet_ids
}

output "subnet_ids" {
  description = "Landing zone subnet IDs"
  value       = module.networking.subnet_ids
}

output "log_analytics_workspace" {
  description = "Centralized monitoring workspace"
  value       = module.monitoring.workspace_name
}
