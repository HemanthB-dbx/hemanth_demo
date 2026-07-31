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

# Supporting compute: cluster policies, (optional) shared clusters, and SQL warehouses.
# Most production ETL runs on job clusters defined in DABs; the clusters here are for
# interactive/dev use and to demonstrate the policy pattern.

resource "databricks_cluster_policy" "this" {
  provider              = databricks.workspace
  for_each              = var.cluster_policies
  name                  = each.key
  definition            = each.value.definition
  description           = each.value.description
  max_clusters_per_user = each.value.max_clusters_per_user
}

resource "databricks_cluster" "this" {
  provider                = databricks.workspace
  for_each                = var.clusters
  cluster_name            = each.key
  spark_version           = each.value.spark_version
  node_type_id            = each.value.node_type_id
  autotermination_minutes = each.value.autotermination_minutes
  data_security_mode      = each.value.data_security_mode
  single_user_name        = each.value.single_user_name
  policy_id               = each.value.policy_key != null ? databricks_cluster_policy.this[each.value.policy_key].id : null
  spark_conf              = each.value.spark_conf
  custom_tags             = each.value.custom_tags

  autoscale {
    min_workers = each.value.min_workers
    max_workers = each.value.max_workers
  }
}

resource "databricks_sql_endpoint" "this" {
  provider                  = databricks.workspace
  for_each                  = var.sql_warehouses
  name                      = each.key
  cluster_size              = each.value.cluster_size
  min_num_clusters          = each.value.min_num_clusters
  max_num_clusters          = each.value.max_num_clusters
  auto_stop_mins            = each.value.auto_stop_mins
  warehouse_type            = each.value.warehouse_type
  enable_serverless_compute = each.value.enable_serverless_compute
}
