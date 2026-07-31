terraform {
  required_version = ">= 1.5"
  required_providers {
    databricks = {
      source  = "databricks/databricks"
      version = ">= 1.50"
    }
  }
}

# Workspace-scoped provider (the consumer = DataWorks 2.0 workspace).
# Auth via env (ARM_CLIENT_ID / ARM_CLIENT_SECRET / ARM_TENANT_ID) or `az login`.
provider "databricks" {
  host = var.databricks_workspace_url
}
