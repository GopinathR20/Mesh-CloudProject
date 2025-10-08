terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.74.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# Resource group
resource "azurerm_resource_group" "rg" {
  name     = "mesh-project-rg"
  location = "Central India"
}

# Container registry
resource "azurerm_container_registry" "acr" {
  name                = "meshregistry${substr(md5(azurerm_resource_group.rg.name), 0, 5)}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = true
}

# Reference existing ACA environment
data "azurerm_container_app_environment" "existing_aca_env" {
  name                = "mesh-aca-env"
  resource_group_name = azurerm_resource_group.rg.name
}

# Container Apps
locals {
  services = [
    "api-gateway",
    "admin-service",
    "classroom-service",
    "discovery-server",
    "user-service",
    "ai-service-1"
  ]
}

resource "azurerm_container_app" "microservices" {
  for_each = toset(local.services)

  name                         = "${each.key}-app"
  container_app_environment_id = data.azurerm_container_app_environment.existing_aca_env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = each.key
      image  = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
      #image  = "${azurerm_container_registry.acr.login_server}/${each.key}:latest"
      cpu    = 0.5
      memory = "1.0Gi"
    }
    min_replicas = 0
    max_replicas = 1
  }

  registry {
    server               = azurerm_container_registry.acr.login_server
    username             = azurerm_container_registry.acr.admin_username
    password_secret_name = "acr-password"
  }

  secret {
    name  = "acr-password"
    value = azurerm_container_registry.acr.admin_password
  }

  ingress {
    external_enabled = each.key == "api-gateway" ? true : false
    target_port      = 8080
    transport        = "auto"
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}
