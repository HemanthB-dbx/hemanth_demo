output "metastore_id" {
  value       = module.uc_metastore.metastore_id
  description = "Metastore ID."
}

output "catalog_names" {
  value       = module.uc_catalog.catalog_names
  description = "Created catalogs."
}

output "schema_full_names" {
  value       = module.uc_catalog.schema_full_names
  description = "Created schemas (fully qualified)."
}

output "group_names" {
  value       = module.identity.group_names
  description = "Created account groups."
}
