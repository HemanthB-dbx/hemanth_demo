terraform {
  required_version = ">= 1.5"
  required_providers {
    databricks = {
      source                = "databricks/databricks"
      version               = ">= 1.50"
      configuration_aliases = [databricks.workspace]
    }
  }
}

# Unity Catalog storage credentials + external locations.
#
# SCOPE NOTE: The ADLS Gen2 storage accounts/containers AND the Azure Databricks Access
# Connector (managed identity) are provisioned by the FedEx infrastructure team
# (out of scope per SOW "storage access"). This module only registers UC credentials and
# external locations that POINT AT those FedEx-provided resources, via placeholder inputs.
resource "databricks_storage_credential" "this" {
  provider       = databricks.workspace
  for_each       = var.storage_credentials
  name           = each.key
  comment        = each.value.comment
  owner          = var.owner
  isolation_mode = "ISOLATION_MODE_ISOLATED"

  azure_managed_identity {
    access_connector_id = each.value.access_connector_id # FedEx-provided
    managed_identity_id = each.value.managed_identity_id  # optional user-assigned MI
  }
}

resource "databricks_external_location" "this" {
  provider        = databricks.workspace
  for_each        = var.external_locations
  name            = each.key
  url             = each.value.url # abfss://<container>@<account>.dfs.core.windows.net/<path> (FedEx-provided)
  credential_name = databricks_storage_credential.this[each.value.credential_key].name
  comment         = each.value.comment
  read_only       = each.value.read_only
  skip_validation = each.value.skip_validation
  owner           = var.owner
}
