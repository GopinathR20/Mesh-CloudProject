# main.tf (CORRECTED CODE: Self-Contained Deployment)

terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.74.0"
    }
    random = { # Add the random provider back for unique names
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# 1. Resource Group
resource "azurerm_resource_group" "rg" {
  name     = "mesh-project-rg"
  location = "Central India"
}

# 2. Container registry (Minimal Cost: Basic SKU)
resource "azurerm_container_registry" "acr" {
  name                = "meshregistry${substr(md5(azurerm_resource_group.rg.name), 0, 5)}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  sku                 = "Basic"
  admin_enabled       = true
}

# 3. CRITICAL FIX: Define the ACA Environment Resource (Managed Kubernetes)
resource "azurerm_container_app_environment" "aca_env" {
  name                = "mesh-aca-env"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  # Note: Log Analytics is omitted for cost control.
}

# 4. Azure Cosmos DB (Free Tier: Basic NoSQL)
resource "azurerm_cosmosdb_account" "cosmos" {
  name                      = "mesh-cosmos-db-${random_integer.suffix.result}"
  resource_group_name       = azurerm_resource_group.rg.name
  location                  = azurerm_resource_group.rg.location
  offer_type                = "Standard"
  kind                      = "GlobalDocumentDB"

  # CRITICAL FOR FREE TIER: Enables the lifetime free limit
  is_free_tier_enabled      = true

  consistency_policy {
    consistency_level = "Session"
  }

  geo_location {
    location          = azurerm_resource_group.rg.location
    failover_priority = 0
  }
}

# 5. Container Apps (All 6 Microservices)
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
  # CRITICAL FIX: Reference the newly defined resource
  container_app_environment_id = azurerm_container_app_environment.aca_env.id
  resource_group_name          = azurerm_resource_group.rg.name
  revision_mode                = "Single"

  template {
    container {
      name   = each.key
      # Placeholder Image for initial deployment
      image  = "mcr.microsoft.com/azuredocs/containerapps-helloworld:latest"
      cpu    = 0.5
      memory = "1.0Gi"
    }
    min_replicas = 0 # CRITICAL: Zero Cost When Idle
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

resource "random_integer" "suffix" {
  min = 10000
  max = 99999
}