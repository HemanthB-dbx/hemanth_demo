# Remote state in an Azure Storage account (FedEx-provided). Values come from a partial
# backend config file: `terraform init -backend-config=backend-<env>.hcl`.
terraform {
  backend "azurerm" {}
}
