terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.16.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-tfstate-nextops"
    storage_account_name = "aq01sa1"
    container_name       = "aqlog"
    key                  = "prod_terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
  resource_provider_registrations = "core"
}
