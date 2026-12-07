terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.90"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstateteolia2027"
    container_name       = "tfstate"
    key                  = "teolia.terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}

# ============================================
# Variables locales dynamiques basées sur le workspace
# ============================================
locals {
  environment = terraform.workspace
  prefix      = "teolia-${local.environment}"
  
  # Noms des ressources (dynamiques selon l'environnement)
  rg_name              = "rg-${local.prefix}"
  vnet_name            = "vnet-${local.prefix}"
  cosmos_db_name       = "cosmos-${local.prefix}"
  cae_name             = "cae-${local.prefix}"
  ca_api_name          = "ca-${local.prefix}-api"
  log_analytics_name   = "log-${local.prefix}"
  
  # Noms fixes (contraintes de nommage Azure : unique global, format strict)
  # Ces ressources doivent garder un nom fixe car elles sont partagées entre environnements
  # OU tu peux ajouter un suffixe si tu veux les isoler par environnement
  storage_account_name = "nouvelagentstorage123"  # Fixe (unique global, déjà créé)
  acr_name             = "acrnouvelagent2026"     # Fixe (unique global, déjà créé)
}

# ============================================
# Resource Group
# ============================================
resource "azurerm_resource_group" "main" {
  name     = local.rg_name
  location = var.location
  tags     = var.tags
}

# ============================================
# Module Réseau
# ============================================
module "network" {
  source = "./modules/network"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  vnet_name           = local.vnet_name
  vnet_cidr           = ["10.0.0.0/16"]
  subnet_cidrs = {
    "container_apps" = "10.0.1.0/24"
    "database"       = "10.0.2.0/24"
  }
  tags = var.tags
}

# ============================================
# Module Storage (Frontend)
# ============================================
module "storage" {
  source = "./modules/storage"
  
  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  storage_account_name = local.storage_account_name  # Fixe (partagé entre envs)
  container_name       = "frontend"
  tags                 = var.tags
}

# ============================================
# Module Database (Cosmos DB)
# ============================================
module "database" {
  source = "./modules/database"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  cosmos_db_name      = local.cosmos_db_name  # Dynamique : cosmos-teolia-dev, cosmos-teolia-staging, etc.
  subnet_id           = module.network.database_subnet_id
  vnet_id             = module.network.vnet_id
  tags                = var.tags
}

# ============================================
# Module Container App (API)
# ============================================
module "api" {
  source = "./modules/containerapp"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  environment_name    = local.cae_name    # Dynamique : cae-teolia-dev
  app_name            = local.ca_api_name # Dynamique : ca-teolia-dev-api
  subnet_id           = module.network.container_apps_subnet_id

  image_name  = var.api_image
  target_port = 3000

  # Credentials ACR (fixes car l'ACR est partagé)
  acr_server   = "${local.acr_name}.azurecr.io"
  acr_username = local.acr_name
  acr_password = var.acr_password

  secrets = {
    "COSMOS_DB_CONNECTION" = module.database.cosmos_db_connection_string
    "COSMOS_KEY"           = module.database.cosmos_db_primary_key
  }

  env_vars = {
    "ENVIRONMENT"          = local.environment  # Dynamique : dev, staging, prod
    "FRONTEND_URL"         = module.storage.primary_web_endpoint
    "COSMOS_ENDPOINT"      = module.database.cosmos_db_endpoint
    "DATABASE_NAME"        = "teolia-db"
    "CONTAINER_NAME"       = "items"
  }
   # "COSMOS_DB_CONNECTION" = "@secretref('cosmos-db-connection')"
   # "COSMOS_KEY"           = "@secretref('cosmos-key')"

  tags       = var.tags
  depends_on = [module.database]
}

# ============================================
# Module ACR (Azure Container Registry)
# ============================================
module "acr" {
  source              = "./modules/acr"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  acr_name            = local.acr_name  # Fixe (partagé entre envs)
  sku                 = "Basic"
}