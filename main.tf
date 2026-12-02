terraform {
  # Състоянието живее в Azure, не на един лаптоп.
  # Така и конвейерът в GitHub Actions работи със същото състояние.
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "tfstatestanislav"
    container_name       = "tfstate"
    key                  = "terraform.tfstate"
  }

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "4c4742ac-88bf-4b76-904e-fbe626894d74"
}

# Случайно число, с което правим имената уникални в целия Azure
resource "random_integer" "ri" {
  min = 10000
  max = 99999
}

resource "azurerm_resource_group" "rg" {
  name     = "${var.resource_group_name}-${random_integer.ri.result}"
  location = var.location

  tags = {
    environment = "demo"
    managed_by  = "terraform"
  }
}

resource "azurerm_service_plan" "plan" {
  name                = "${var.app_service_plan_name}-${random_integer.ri.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  os_type             = "Linux"
  sku_name            = "F1"
}

resource "azurerm_linux_web_app" "app" {
  name                = "${var.app_service_name}-${random_integer.ri.result}"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  service_plan_id     = azurerm_service_plan.plan.id

  site_config {
    # F1 е безплатен план и не поддържа "always on"
    always_on = false

    application_stack {
      node_version = var.node_version
    }
  }
}

resource "azurerm_app_service_source_control" "sc" {
  app_id   = azurerm_linux_web_app.app.id
  repo_url = var.github_repo_url
  branch   = var.github_branch

  # Репото е чуждо — няма как да пуснем CI/CD в него, затова ръчна интеграция
  use_manual_integration = true
}
