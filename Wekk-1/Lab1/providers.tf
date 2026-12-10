terraform {
  required_version = ">= 1.15"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.14.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
    random = {
      source  = "hashicorp/random"
      version = "3.9.1"
    }
  }
  backend "azurerm" {
    resource_group_name  = "rg-terraform-code"
    storage_account_name = "codestoragedishant"
    container_name       = "tfstate"
    key                  = "w1-network.tfstate"
  }
}

provider "azurerm" {
  features {

  }

  # Shared access keys are off on the storage account, so Terraform must use Entra ID to reach storage
  storage_use_azuread = true
}