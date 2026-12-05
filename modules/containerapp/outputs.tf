output "app_url" {
  value       = "https://${azurerm_container_app.api.latest_revision_fqdn}"
  description = "URL publique de l'application Container Apps"
}

output "app_fqdn" {
  value       = azurerm_container_app.api.latest_revision_fqdn
  description = "FQDN de l'application"
}