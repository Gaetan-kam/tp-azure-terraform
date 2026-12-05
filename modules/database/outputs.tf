output "cosmos_db_endpoint" {
  value       = azurerm_cosmosdb_account.main.endpoint
  description = "Endpoint de l'API Cosmos DB"
}

output "cosmos_db_primary_key" {
  value       = azurerm_cosmosdb_account.main.primary_key
  description = "Clé primaire de Cosmos DB"
  sensitive   = true
}

output "cosmos_db_connection_string" {
  value       = azurerm_cosmosdb_account.main.primary_sql_connection_string
  description = "Connection string de Cosmos DB"
  sensitive   = true
}

output "database_name" {
  value       = azurerm_cosmosdb_sql_database.main.name
  description = "Nom de la base de données"
}

output "container_name" {
  value       = azurerm_cosmosdb_sql_container.main.name
  description = "Nom du container"
}