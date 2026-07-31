output "consumer_metastore_sharing_id" {
  value       = data.databricks_current_metastore.this.metastore_info[0].global_metastore_id
  description = "Give this global metastore ID to the Atlas producer team to create the Delta Sharing recipient."
}
