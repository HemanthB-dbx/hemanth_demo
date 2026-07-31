output "cluster_policy_ids" {
  value       = { for k, p in databricks_cluster_policy.this : k => p.id }
  description = "Map of cluster policy name -> ID."
}

output "cluster_ids" {
  value       = { for k, c in databricks_cluster.this : k => c.id }
  description = "Map of cluster name -> ID."
}

output "sql_warehouse_ids" {
  value       = { for k, w in databricks_sql_endpoint.this : k => w.id }
  description = "Map of SQL warehouse name -> ID."
}
