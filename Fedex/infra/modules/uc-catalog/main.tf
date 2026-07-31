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

# Unity Catalog catalogs, schemas and volumes for the Zone x Environment model
# (inbound / curated / outbound / shared / reference). Fully data-driven from var.catalogs
# so new data products or zones are added by editing tfvars, not code.
locals {
  # catalog.schema
  schemas = merge([
    for cat_key, cat in var.catalogs : {
      for sch_key, sch in cat.schemas : "${cat_key}.${sch_key}" => {
        catalog    = cat_key
        schema     = sch_key
        comment    = sch.comment
        properties = sch.properties
      }
    }
  ]...)

  # catalog.schema.volume
  volumes = merge([
    for cat_key, cat in var.catalogs : merge([
      for sch_key, sch in cat.schemas : {
        for vol_key, vol in sch.volumes : "${cat_key}.${sch_key}.${vol_key}" => {
          catalog          = cat_key
          schema           = sch_key
          volume           = vol_key
          volume_type      = vol.volume_type
          storage_location = vol.storage_location
          comment          = vol.comment
        }
      }
    ]...)
  ]...)
}

resource "databricks_catalog" "this" {
  provider       = databricks.workspace
  for_each       = var.catalogs
  name           = each.key
  metastore_id   = var.metastore_id
  storage_root   = each.value.storage_root # external location URL for managed storage; null = metastore default
  comment        = each.value.comment
  isolation_mode = each.value.isolation_mode
  owner          = each.value.owner
  properties     = each.value.properties
}

resource "databricks_schema" "this" {
  provider     = databricks.workspace
  for_each     = local.schemas
  catalog_name = databricks_catalog.this[each.value.catalog].name
  name         = each.value.schema
  comment      = each.value.comment
  properties   = each.value.properties
}

resource "databricks_volume" "this" {
  provider         = databricks.workspace
  for_each         = local.volumes
  name             = each.value.volume
  catalog_name     = databricks_catalog.this[each.value.catalog].name
  schema_name      = databricks_schema.this["${each.value.catalog}.${each.value.schema}"].name
  volume_type      = each.value.volume_type
  storage_location = each.value.storage_location # required only for EXTERNAL volumes
  comment          = each.value.comment
}
