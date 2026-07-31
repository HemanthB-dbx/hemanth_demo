terraform {
  required_version = ">= 1.5"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.75"
    }
  }
}

# Databricks workspace (Azure).
#
# SCOPE NOTE: The VNet, subnets, and NSG associations referenced below are provisioned
# by the FedEx networking/infrastructure team and are OUT OF SCOPE for this codebase
# (see SOW "no networking or infrastructure setup on Azure"). They are consumed here as
# input variables (placeholders) so they can be replaced with real IDs in the client env.
#
# Premium SKU is REQUIRED: Unity Catalog, RBAC, cluster policies, row/column-level
# security (ABAC), and Delta Sharing all depend on the Premium tier.
resource "azurerm_databricks_workspace" "this" {
  name                        = var.workspace_name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  sku                         = var.sku
  managed_resource_group_name = var.managed_resource_group_name
  tags                        = var.tags

  # VNet injection into a FedEx-provided VNet. When enable_vnet_injection = false the
  # workspace falls back to a Databricks-managed VNet (typically dev-only).
  dynamic "custom_parameters" {
    for_each = var.enable_vnet_injection ? [1] : []
    content {
      no_public_ip                                         = var.no_public_ip
      virtual_network_id                                   = var.virtual_network_id
      public_subnet_name                                   = var.public_subnet_name
      private_subnet_name                                  = var.private_subnet_name
      public_subnet_network_security_group_association_id  = var.public_subnet_nsg_association_id
      private_subnet_network_security_group_association_id = var.private_subnet_nsg_association_id
    }
  }
}
