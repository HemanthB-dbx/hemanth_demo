output "group_names" {
  value       = { for k, g in databricks_group.this : k => g.display_name }
  description = "Map of logical group key -> display name, for use in grant definitions."
}

output "group_ids" {
  value       = { for k, g in databricks_group.this : k => g.id }
  description = "Map of logical group key -> group ID."
}

output "service_principal_application_ids" {
  value       = { for k, s in databricks_service_principal.this : k => s.application_id }
  description = "Map of logical SP key -> application (client) ID, for use as grant principals."
}
