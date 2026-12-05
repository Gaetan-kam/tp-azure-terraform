output "storage_account_name" {
  value       = azurerm_storage_account.frontend.name
  description = "Nom du storage account créé"
}

output "primary_web_endpoint" {
  value       = azurerm_storage_account.frontend.primary_web_endpoint
  description = "URL du site statique (front React)"
}

output "primary_blob_endpoint" {
  value       = azurerm_storage_account.frontend.primary_blob_endpoint
  description = "Endpoint blob principal"
}

output "storage_account_id" {
  value       = azurerm_storage_account.frontend.id
  description = "ID du storage account"
}