terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "main" {
  name     = "rg-teolia-dev"
  location = var.location
  tags     = var.tags
}

resource "azurerm_storage_account" "tfstate" {
  name                     = "tfstatenouvelagent2026"
  resource_group_name      = azurerm_resource_group.main.name
  location                 = azurerm_resource_group.main.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_name  = azurerm_storage_account.tfstate.name
  container_access_type = "private"
}

module "network" {
  source = "../../modules/network"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  vnet_name           = "vnet-teolia-dev"
  vnet_cidr           = ["10.0.0.0/16"]
  subnet_cidrs = {
    "container_apps" = "10.0.1.0/24"
    "database"       = "10.0.2.0/24"
  }
  tags = var.tags
}

module "storage" {
  source = "../../modules/storage"
  
  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  storage_account_name = "nouvelagentstorage123"
  container_name       = "frontend"
  tags                 = var.tags
}

module "database" {
  source = "../../modules/database"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  cosmos_db_name      = "cosmos-teolia-dev"
  subnet_id           = module.network.database_subnet_id
  tags                = var.tags
}

module "api" {
  source = "../../modules/containerapp"

  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  environment_name    = "cae-teolia-dev"
  app_name            = "ca-teolia-api-dev"
  subnet_id           = module.network.container_apps_subnet_id

  image_name  = var.api_image
  target_port = 80

  # ✅ Credentials ACR
  acr_server   = "acrnouvelagent2026.azurecr.io"
  acr_username = "acrnouvelagent2026"
  acr_password = var.acr_password

  secrets = {
    "cosmos-db-connection" = module.database.cosmos_db_connection_string
    "cosmos-key"           = module.database.cosmos_db_primary_key
  }

  env_vars = {
    "ENVIRONMENT"          = "dev"
    "FRONTEND_URL"         = module.storage.primary_web_endpoint
    "COSMOS_ENDPOINT"      = module.database.cosmos_db_endpoint
    "DATABASE_NAME"        = "appdb"
    "CONTAINER_NAME"       = "items"
    "COSMOS_DB_CONNECTION" = "@secretref('cosmos-db-connection')"
    "COSMOS_KEY"           = "@secretref('cosmos-key')"
  }

  tags       = var.tags
  depends_on = [module.database]
}

module "acr" {
  source              = "../../modules/acr"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  acr_name            = "acrnouvelagent2026"
  sku                 = "Basic"
}