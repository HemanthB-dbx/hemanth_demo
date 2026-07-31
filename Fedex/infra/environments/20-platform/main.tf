# Layer 20 - Platform (Unity Catalog, identity, storage, catalogs, grants, compute, objects).
# Depends on layer 10 having created the workspace (or a FedEx-provided workspace URL/ID).

module "identity" {
  source    = "../../modules/identity"
  providers = { databricks.accounts = databricks.accounts }

  groups             = var.groups
  service_principals = var.service_principals
}

module "uc_metastore" {
  source    = "../../modules/uc-metastore"
  providers = { databricks.accounts = databricks.accounts }

  create_metastore      = var.create_metastore
  existing_metastore_id = var.existing_metastore_id
  metastore_name        = var.metastore_name
  region                = var.region
  owner                 = var.metastore_owner_group
  workspace_ids         = [var.databricks_workspace_numeric_id]

  depends_on = [module.identity]
}

module "uc_storage" {
  source    = "../../modules/uc-storage"
  providers = { databricks.workspace = databricks.workspace }

  owner               = var.uc_owner_group
  storage_credentials = var.storage_credentials
  external_locations  = var.external_locations

  depends_on = [module.uc_metastore]
}

module "uc_catalog" {
  source    = "../../modules/uc-catalog"
  providers = { databricks.workspace = databricks.workspace }

  metastore_id = module.uc_metastore.metastore_id
  catalogs     = var.catalogs

  depends_on = [module.uc_storage]
}

module "uc_grants" {
  source    = "../../modules/uc-grants"
  providers = { databricks.workspace = databricks.workspace }

  catalog_grants            = var.catalog_grants
  schema_grants             = var.schema_grants
  volume_grants             = var.volume_grants
  external_location_grants  = var.external_location_grants
  storage_credential_grants = var.storage_credential_grants

  depends_on = [module.uc_catalog, module.identity]
}

module "compute" {
  source    = "../../modules/compute"
  providers = { databricks.workspace = databricks.workspace }

  cluster_policies = var.cluster_policies
  clusters         = var.clusters
  sql_warehouses   = var.sql_warehouses
}

module "workspace_objects" {
  source    = "../../modules/workspace-objects"
  providers = { databricks.workspace = databricks.workspace }

  directories           = var.directories
  directory_permissions = var.directory_permissions
}
