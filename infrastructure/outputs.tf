output "acr_login_server" {
  description = "The fully qualified login server address for the Azure Container Registry."
  value       = azurerm_container_registry.acr.login_server
}

output "aca_environment_name" {
  description = "The name of the Azure Container Apps Environment."
  value       = azurerm_container_app_environment.aca_env.name
}

output "resource_group_name" {
  description = "The name of the Resource Group."
  value       = azurerm_resource_group.rg.name
}

output "cosmos_db_uri" {
  description = "Cosmos DB URI endpoint."
  value       = azurerm_cosmosdb_account.cosmos.endpoint
}

output "cosmos_db_primary_key" {
  description = "Primary key for Cosmos DB account."
  value       = azurerm_cosmosdb_account.cosmos.primary_key
  sensitive   = true
}
