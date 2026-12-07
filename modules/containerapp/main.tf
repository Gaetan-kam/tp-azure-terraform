resource "azurerm_log_analytics_workspace" "main" {
  name                = "log-${var.environment_name}"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = 30
  tags                = var.tags
}

resource "azurerm_container_app_environment" "main" {
  name                       = var.environment_name
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.main.id
  infrastructure_subnet_id   = var.subnet_id
  tags                       = var.tags

  lifecycle {
    ignore_changes = [
      infrastructure_resource_group_name,
    ]
  }
}

resource "azurerm_container_app" "api" {
  name                         = var.app_name
  container_app_environment_id = azurerm_container_app_environment.main.id
  resource_group_name          = var.resource_group_name
  revision_mode                = "Single"

  # Secret pour le mot de passe ACR
  secret {
    name  = "acr-password"
    value = var.acr_password
  }

  # Registry : password_secret_name référence le secret ci-dessus
  registry {
    server               = var.acr_server
    username             = var.acr_username
    password_secret_name = "acr-password"
  }

  ingress {
    external_enabled = true
    target_port      = var.target_port
    transport        = "auto"

    traffic_weight {
      percentage      = 100
      latest_revision = true
    }
  }

  dynamic "secret" {
    for_each = var.secrets
    content {
      name  = secret.key
      value = secret.value
    }
  }

  template {
  min_replicas = 1
  max_replicas = 3

  container {
    name   = "api"
    image  = var.image_name
    cpu    = 0.25
    memory = "0.5Gi"

    # Variables d'env normales
    dynamic "env" {
      for_each = { for k, v in var.env_vars : k => v if !can(regex("^@secretref", v)) }
      content {
        name  = env.key
        value = env.value
      }
    }

    # Variables d'env qui référencent des secrets
    dynamic "env" {
      for_each = { for k, v in var.env_vars : k => v if can(regex("^@secretref", v)) }
      content {
        name        = env.key
        secret_name = regex("'(.+)'", env.value)[0]
      }
    }

    # Secrets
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

  lifecycle {
    ignore_changes = [
      workload_profile_name,
    ]
  }
}