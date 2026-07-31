output "external_location_urls" {
  value       = { for k, e in databricks_external_location.this : k => e.url }
  description = "Map of external location name -> URL, used as catalog storage_root inputs."
}

output "external_location_names" {
  value       = { for k, e in databricks_external_location.this : k => e.name }
  description = "Map of external location logical key -> name."
}

output "storage_credential_names" {
  value       = { for k, c in databricks_storage_credential.this : k => c.name }
  description = "Map of storage credential logical key -> name."
}
