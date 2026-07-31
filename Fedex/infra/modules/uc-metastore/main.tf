terraform {
  required_version = ">= 1.5"
  required_providers {
    databricks = {
      source                = "databricks/databricks"
      version               = ">= 1.50"
      configuration_aliases = [databricks.accounts]
    }
  }
}

# Unity Catalog metastore (account-level resource).
#
# Set create_metastore = false and pass existing_metastore_id if the target region
# already has an auto-provisioned metastore you must reuse.
#
# Best practice: no storage_root at the metastore level; managed storage is defined
# per-catalog (see the uc-catalog / uc-storage modules) for cleaner isolation.
resource "databricks_metastore" "this" {
  provider      = databricks.accounts
  count         = var.create_metastore ? 1 : 0
  name          = var.metastore_name
  region        = var.region
  owner         = var.owner
  force_destroy = var.force_destroy
}

locals {
  metastore_id = var.create_metastore ? databricks_metastore.this[0].id : var.existing_metastore_id
}

resource "databricks_metastore_assignment" "this" {
  provider     = databricks.accounts
  for_each     = toset(var.workspace_ids)
  metastore_id = local.metastore_id
  workspace_id = each.value
}
