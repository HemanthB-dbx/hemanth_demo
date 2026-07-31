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

# Workspace objects: folders (shared directories) and their ACLs.
resource "databricks_directory" "this" {
  provider = databricks.workspace
  for_each = toset(var.directories)
  path     = each.value
}

resource "databricks_permissions" "directory" {
  provider       = databricks.workspace
  for_each       = var.directory_permissions
  directory_path = each.key

  dynamic "access_control" {
    for_each = each.value
    content {
      group_name             = access_control.value.group_name
      service_principal_name = access_control.value.service_principal_name
      permission_level       = access_control.value.permission_level
    }
  }

  depends_on = [databricks_directory.this]
}
