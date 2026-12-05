# 1. Log Analytics Workspace (Obligatoire pour Container Apps)
resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${var.environment_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  
  tags = var.tags
}

# 2. Container Apps Environment
resource "azurerm_container_app_environment" "main" {
  name                       = var.environment_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  
  infrastructure_subnet_id = var.subnet_id
  
  tags = var.tags

  # ✅ Empêche la destruction/reconstruction à chaque apply
  lifecycle {
    ignore_changes = [
      infrastructure_resource_group_name,
      # workload_profile_name supprimé car il n'existe pas sur cette ressource
      docker_bridge_cidr,
      platform_reserved_cidr,
      platform_reserved_dns_ip_address,
    ]
  }
}

# 3. Container App (L'API)
resource "azurerm_container_app" "api" {
  name                         = var.app_name
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"
  
  # Ingress (Exposition de l'application)
  ingress {
    external_enabled = true
    target_port      = var.target_port
    transport        = "auto"
    
    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  # Bloc Secrets
  dynamic "secret" {
    for_each = var.secrets
    content {
      name  = secret.key
      value = secret.value
    }
  }

  # Bloc Template (Le conteneur lui-même)
  template {
    min_replicas = 1
    max_replicas = 3
    
    container {
      name   = "api"
      image  = var.image_name
      cpu    = 0.25
      memory = "0.5Gi"
      
      # Variables d'environnement classiques
      dynamic "env" {
        for_each = var.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }
      
      # Injection des secrets en tant que variables d'environnement
      dynamic "env" {
        for_each = var.secrets
        content {
          name        = env.key
          secret_name = env.key
        }
      }
    }
  }
  
  tags = var.tags

  # ✅ Empêche la destruction/reconstruction à chaque apply
  lifecycle {
    ignore_changes = [
      workload_profile_name, # ✅ Ici, il est valide car c'est une ressource Container App
      latest_revision_fqdn,
      latest_revision_name,
      outbound_ip_addresses,
      template[0].revision_suffix,
      ingress[0].exposed_port,
      ingress[0].fqdn,
    ]
  }
}