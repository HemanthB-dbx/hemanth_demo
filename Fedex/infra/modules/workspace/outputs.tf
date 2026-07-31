output "workspace_azure_resource_id" {
  value       = azurerm_databricks_workspace.this.id
  description = "Azure resource ID of the workspace (used by the databricks provider for auth)."
}

output "workspace_url" {
  value       = "https://${azurerm_databricks_workspace.this.workspace_url}"
  description = "Workspace URL (host) consumed by the workspace-scoped databricks provider in layer 20."
}

output "workspace_numeric_id" {
  value       = azurerm_databricks_workspace.this.workspace_id
  description = "Databricks numeric workspace ID (used for metastore assignment)."
}
