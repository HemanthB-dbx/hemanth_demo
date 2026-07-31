# These outputs feed layer 20 (20-platform). After `terraform apply`, copy them into
# 20-platform's tfvars, or wire them via a terraform_remote_state data source.
output "workspace_url" {
  value       = module.workspace.workspace_url
  description = "Set this as databricks_workspace_url in 20-platform tfvars."
}

output "workspace_numeric_id" {
  value       = module.workspace.workspace_numeric_id
  description = "Set this as databricks_workspace_numeric_id in 20-platform tfvars."
}

output "workspace_azure_resource_id" {
  value       = module.workspace.workspace_azure_resource_id
  description = "Azure resource ID of the workspace."
}
