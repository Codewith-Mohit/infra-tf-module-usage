terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 4.0"
    }
  }
}

# Provider for managing resources in development subscription
provider "azurerm" {
  features {}
  # use_oidc = true
  # subscription_id = var.development_subscription_id
}



