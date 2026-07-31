output "granted_catalogs" {
  value       = keys(var.catalog_grants)
  description = "Catalogs that have grants managed by this module."
}

output "granted_schemas" {
  value       = keys(var.schema_grants)
  description = "Schemas that have grants managed by this module."
}
