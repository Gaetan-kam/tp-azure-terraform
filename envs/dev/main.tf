# Configuration du provider Azure
terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
  backend "azurerm" {
    # La configuration sera passée via les arguments -backend-config
  }
}

provider "azurerm" {
  features {}
}


# Resource Group principal
resource "azurerm_resource_group" "main" {
  name     = "rg-teolia-dev"
  location = var.location
  
  tags = var.tags
}

# --- Backend Distant pour le State Terraform ---
resource "azurerm_storage_account" "tfstate" {
  name                     = "tfstatenouvelagent2026"             # ⚠️ RENDS CE NOM UNIQUE (ex: tfstate + tes initiales + chiffres). Minuscules et chiffres uniquement, 3-24 caractères.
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

# 1. Module Réseau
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

# 2. Module Storage (Frontend)
module "storage" {
  source = "../../modules/storage"
  
  resource_group_name  = azurerm_resource_group.main.name
  location             = var.location
  storage_account_name = var.storage_account_name
  container_name       = "frontend"
  tags                 = var.tags
}

# 3. Module Database (Cosmos DB)
module "database" {
  source = "../../modules/database"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  cosmos_db_name      = "cosmos-teolia-dev"
  subnet_id           = module.network.database_subnet_id
  tags                = var.tags
}

# 4. Module Container App (API)
module "api" {
  source = "../../modules/containerapp"
  
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location
  environment_name    = "cae-teolia-dev"
  app_name            = "ca-teolia-api-dev"
  subnet_id           = module.network.container_apps_subnet_id
  
  # NOTE : On garde l'image de test Microsoft pour valider que l'infra se déploie.
  # On changera pour "teolia/api:latest" et le port 3000 une fois le pipeline CI/CD en place.
  image_name  = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
  target_port = 80
  
  # Secrets (Azure impose minuscules et tirets uniquement)
  secrets = {
    "cosmos-db-connection" = module.database.cosmos_db_connection_string
    "cosmos-key"           = module.database.cosmos_db_primary_key
  }
  
  # Variables d'environnement
  env_vars = {
    "ENVIRONMENT"      = "dev"
    "FRONTEND_URL"     = module.storage.primary_web_endpoint
    "COSMOS_ENDPOINT"  = module.database.cosmos_db_endpoint
    "DATABASE_NAME"    = "appdb"
    "CONTAINER_NAME"   = "items"
    
    # Injection sécurisée des secrets via la syntaxe @secretref d'Azure
    "COSMOS_DB_CONNECTION" = "@secretref('cosmos-db-connection')"
    "COSMOS_KEY"           = "@secretref('cosmos-key')"
  }
  
  tags = var.tags
  
  # Dépendance explicite pour s'assurer que la DB est prête avant l'API
  depends_on = [module.database]
}

# 5. module ACR 

module "acr" {
  source              = "../../modules/acr"
  resource_group_name = azurerm_resource_group.main.name
  location            = var.location                 
  acr_name            = "acrnouvelagent2026"               
  sku                 = "Basic"
}