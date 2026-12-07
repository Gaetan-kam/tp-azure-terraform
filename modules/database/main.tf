# ==========================================
# 1. Compte Cosmos DB (Ton code existant)
# ==========================================
resource "azurerm_cosmosdb_account" "main" {
  name                = "cosmos-teolia-dev" # ou ta variable de nom
  location            = var.location
  resource_group_name = var.resource_group_name
  offer_type          = "Standard"
  kind                = "GlobalDocumentDB"

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = var.location
    failover_priority = 0
  }

  # Sécurité : on bloque l'accès public
  public_network_access_enabled = false
}

# ==========================================
# 2. Base de données et Conteneur (Ton code existant)
# ==========================================
resource "azurerm_cosmosdb_sql_database" "main" {
  name                = "teolia-db"
  resource_group_name = azurerm_cosmosdb_account.main.resource_group_name
  account_name        = azurerm_cosmosdb_account.main.name
}

resource "azurerm_cosmosdb_sql_container" "main" {
  name                = "items"
  resource_group_name = azurerm_cosmosdb_account.main.resource_group_name
  account_name        = azurerm_cosmosdb_account.main.name
  database_name       = azurerm_cosmosdb_sql_database.main.name
  partition_key_paths = ["/id"]
}

# ==========================================
# 3. Private DNS Zone (L'élément manquant)
# ==========================================
resource "azurerm_private_dns_zone" "cosmos_db" {
  name                = "privatelink.documents.azure.com"
  resource_group_name = var.resource_group_name
}


# ==========================================
# 4. Liaison de la DNS Zone au VNet
# ==========================================
resource "azurerm_private_dns_zone_virtual_network_link" "cosmos_db" {
  name                  = "cosmos-db-vnet-link"
  resource_group_name   = var.resource_group_name
  private_dns_zone_name = azurerm_private_dns_zone.cosmos_db.name
  virtual_network_id    = var.vnet_id # Assure-toi que cette variable est passée au module
  registration_enabled  = false
}

# ==========================================
# 5. Private Endpoint (Mis à jour avec le groupe DNS)
# ==========================================
resource "azurerm_private_endpoint" "cosmos_db" {
  name                = "pe-cosmos-db"
  location            = var.location
  resource_group_name = var.resource_group_name
  subnet_id           = var.subnet_id

  private_service_connection {
    name                           = "cosmos-db-connection"
    private_connection_resource_id = azurerm_cosmosdb_account.main.id
    subresource_names              = ["sql"]
    is_manual_connection           = false
  }

  # C'est ce bloc qui lie l'endpoint à la zone DNS privée
  private_dns_zone_group {
    name                 = "default"
    private_dns_zone_ids = [azurerm_private_dns_zone.cosmos_db.id]
  }
}