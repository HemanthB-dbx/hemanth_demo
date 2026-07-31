terraform {
  required_version = ">= 1.5"
  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = ">= 1.50"
    }
  }
}

# Account-level provider: metastore, groups, service principals.
# Auth via Azure SP env vars (ARM_CLIENT_ID / ARM_CLIENT_SECRET / ARM_TENANT_ID) or `az login`.
provider "databricks" {
  alias      = "accounts"
  host       = "https://accounts.azuredatabricks.net"
  account_id = var.databricks_account_id
}

# Workspace-level provider: catalogs, grants, compute, workspace objects.
# host = workspace URL from layer 10 output (or a FedEx-created workspace).
provider "databricks" {
  alias = "workspace"
  host  = var.databricks_workspace_url
}
