output "catalog_names" {
  value       = { for k, c in databricks_catalog.this : k => c.name }
  description = "Map of catalog logical key -> catalog name."
}

output "schema_full_names" {
  value       = { for k, s in databricks_schema.this : k => "${s.catalog_name}.${s.name}" }
  description = "Map of catalog.schema key -> fully qualified schema name."
}

output "volume_full_names" {
  value       = { for k, v in databricks_volume.this : k => "${v.catalog_name}.${v.schema_name}.${v.name}" }
  description = "Map of catalog.schema.volume key -> fully qualified volume name."
}
