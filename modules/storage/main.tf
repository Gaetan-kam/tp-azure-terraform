# Storage Account pour héberger le front React (SPA)
resource "azurerm_storage_account" "frontend" {
  name                     = var.storage_account_name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
  
  # Activer le site statique pour héberger le front
  static_website {
    index_document     = "index.html"
    error_404_document = "index.html"  # Important pour les SPA React (routing côté client)
  }
  
  tags = var.tags
}

# Container blob (optionnel, pour stocker d'autres fichiers si besoin)
resource "azurerm_storage_container" "assets" {
  name                  = var.container_name
  storage_account_name  = azurerm_storage_account.frontend.name
  container_access_type = "blob"  # Accès public en lecture seule pour les blobs
}