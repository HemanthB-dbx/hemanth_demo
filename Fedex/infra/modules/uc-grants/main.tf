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

# RBAC grants across UC securables. Each databricks_grants resource is AUTHORITATIVE for
# its securable (it manages the full grant set), so keep all grants for a securable in one
# map entry. Principals are account group display names or SP application IDs.

resource "databricks_grants" "catalog" {
  provider = databricks.workspace
  for_each = var.catalog_grants
  catalog  = each.key

  dynamic "grant" {
    for_each = each.value
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}

resource "databricks_grants" "schema" {
  provider = databricks.workspace
  for_each = var.schema_grants
  schema   = each.key # fully qualified "catalog.schema"

  dynamic "grant" {
    for_each = each.value
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}

resource "databricks_grants" "volume" {
  provider = databricks.workspace
  for_each = var.volume_grants
  volume   = each.key # fully qualified "catalog.schema.volume"

  dynamic "grant" {
    for_each = each.value
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}

resource "databricks_grants" "external_location" {
  provider          = databricks.workspace
  for_each          = var.external_location_grants
  external_location = each.key

  dynamic "grant" {
    for_each = each.value
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}

resource "databricks_grants" "storage_credential" {
  provider           = databricks.workspace
  for_each           = var.storage_credential_grants
  storage_credential = each.key

  dynamic "grant" {
    for_each = each.value
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}
