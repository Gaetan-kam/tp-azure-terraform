output "vnet_id" {
  value       = azurerm_virtual_network.main.id
  description = "ID du VNet créé"
}

output "vnet_name" {
  value       = azurerm_virtual_network.main.name
  description = "Nom du VNet créé"
}

output "container_apps_subnet_id" {
  value       = azurerm_subnet.container_apps.id
  description = "ID du subnet pour Container Apps"
}

output "database_subnet_id" {
  value       = azurerm_subnet.database.id
  description = "ID du subnet pour la base de données"
}