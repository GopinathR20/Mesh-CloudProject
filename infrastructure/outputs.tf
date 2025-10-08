# outputs.tf

output "acr_login_server" {
  description = "The fully qualified login server address for the Azure Container Registry."
  value       = azurerm_container_registry.acr.login_server
}

output "aca_environment_name" {
  description = "The name of the Azure Container Apps Environment."
  value       = data.azurerm_container_app_environment.existing_aca_env.name
}

output "resource_group_name" {
  description = "The name of the Resource Group."
  value       = azurerm_resource_group.rg.name
}
