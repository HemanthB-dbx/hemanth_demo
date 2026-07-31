variable "environment" {
  type        = string
  description = "Environment name: dev | test | prod."
}

# --- Account / workspace wiring (from layer 10 outputs or FedEx-provided) ---
variable "databricks_account_id" {
  type        = string
  description = "Databricks account ID. FedEx-provided."
}

variable "databricks_workspace_url" {
  type        = string
  description = "Workspace URL (host). From layer 10 output workspace_url."
}

variable "databricks_workspace_numeric_id" {
  type        = string
  description = "Databricks numeric workspace ID. From layer 10 output workspace_numeric_id."
}

variable "region" {
  type        = string
  description = "Azure region for the metastore."
}

# --- Metastore ---
variable "create_metastore" {
  type    = bool
  default = true
}
variable "existing_metastore_id" {
  type    = string
  default = null
}
variable "metastore_name" {
  type    = string
  default = "dataworks2-us"
}
variable "metastore_owner_group" {
  type        = string
  default     = null
  description = "Account group that owns the metastore (must exist in var.groups or already)."
}

# --- Identity ---
variable "groups" {
  type = map(object({
    display_name         = string
    allow_cluster_create = optional(bool, false)
  }))
  default = {}
}
variable "service_principals" {
  type = map(object({
    display_name   = string
    application_id = optional(string)
    member_of      = optional(list(string), [])
  }))
  default = {}
}

# --- UC storage (references FedEx-provided ADLS + Access Connector) ---
variable "storage_credentials" {
  type = map(object({
    access_connector_id = string
    managed_identity_id = optional(string)
    comment             = optional(string, "")
  }))
  default = {}
}
variable "external_locations" {
  type = map(object({
    url             = string
    credential_key  = string
    comment         = optional(string, "")
    read_only       = optional(bool, false)
    skip_validation = optional(bool, false)
  }))
  default = {}
}
variable "uc_owner_group" {
  type        = string
  default     = null
  description = "Account group that owns storage credentials / external locations."
}

# --- UC catalogs (Zone x Environment) ---
variable "catalogs" {
  type = map(object({
    storage_root   = optional(string)
    comment        = optional(string, "")
    isolation_mode = optional(string, "ISOLATED")
    owner          = optional(string)
    properties     = optional(map(string), {})
    schemas = map(object({
      comment    = optional(string, "")
      properties = optional(map(string), {})
      volumes = optional(map(object({
        volume_type      = optional(string, "MANAGED")
        storage_location = optional(string)
        comment          = optional(string, "")
      })), {})
    }))
  }))
  default = {}
}

# --- Grants ---
variable "catalog_grants" {
  type    = map(list(object({ principal = string, privileges = list(string) })))
  default = {}
}
variable "schema_grants" {
  type    = map(list(object({ principal = string, privileges = list(string) })))
  default = {}
}
variable "volume_grants" {
  type    = map(list(object({ principal = string, privileges = list(string) })))
  default = {}
}
variable "external_location_grants" {
  type    = map(list(object({ principal = string, privileges = list(string) })))
  default = {}
}
variable "storage_credential_grants" {
  type    = map(list(object({ principal = string, privileges = list(string) })))
  default = {}
}

# --- Compute ---
variable "cluster_policies" {
  type = map(object({
    definition            = string
    description           = optional(string)
    max_clusters_per_user = optional(number)
  }))
  default = {}
}
variable "clusters" {
  type = map(object({
    spark_version           = string
    node_type_id            = string
    autotermination_minutes = optional(number, 30)
    min_workers             = optional(number, 1)
    max_workers             = optional(number, 4)
    data_security_mode      = optional(string, "USER_ISOLATION")
    single_user_name        = optional(string)
    policy_key              = optional(string)
    spark_conf              = optional(map(string), {})
    custom_tags             = optional(map(string), {})
  }))
  default = {}
}
variable "sql_warehouses" {
  type = map(object({
    cluster_size              = optional(string, "Small")
    min_num_clusters          = optional(number, 1)
    max_num_clusters          = optional(number, 1)
    auto_stop_mins            = optional(number, 10)
    warehouse_type            = optional(string, "PRO")
    enable_serverless_compute = optional(bool, false)
  }))
  default = {}
}

# --- Workspace objects ---
variable "directories" {
  type    = list(string)
  default = []
}
variable "directory_permissions" {
  type = map(list(object({
    group_name             = optional(string)
    service_principal_name = optional(string)
    permission_level       = string
  })))
  default = {}
}
