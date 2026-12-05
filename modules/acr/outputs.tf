output "login_server" {
  description = "URL du serveur de connexion ACR"
  value       = azurerm_container_registry.this.login_server
}

output "id" {
  description = "ID de la ressource ACR"
  value       = azurerm_container_registry.this.id
}