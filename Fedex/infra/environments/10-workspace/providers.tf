terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.75"
    }
  }
}

# Auth is supplied via environment (ARM_CLIENT_ID / ARM_CLIENT_SECRET / ARM_TENANT_ID /
# ARM_SUBSCRIPTION_ID) or `az login`. NEVER hardcode credentials in this repo.
provider "azurerm" {
  features {}
  subscription_id = var.azure_subscription_id
}
