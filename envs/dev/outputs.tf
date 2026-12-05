# URLs des services déployés
output "api_url" {
  value       = module.api.app_url
  description = "URL publique de l'API Container Apps"
}

output "frontend_url" {
  value       = module.storage.primary_web_endpoint
  description = "URL du frontend (Blob Storage)"
}

output "cosmos_db_endpoint" {
  value       = module.database.cosmos_db_endpoint
  description = "Endpoint Cosmos DB"
  sensitive   = true
}

output "resource_group" {
  value       = azurerm_resource_group.main.name
  description = "Nom du Resource Group"
}