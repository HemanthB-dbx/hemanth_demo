variable "cluster_policies" {
  description = "Cluster policies keyed by name. definition is a JSON string (use jsonencode in tfvars)."
  type = map(object({
    definition            = string
    description           = optional(string)
    max_clusters_per_user = optional(number)
  }))
  default = {}
}

variable "clusters" {
  description = "Interactive/all-purpose clusters keyed by name. policy_key references var.cluster_policies."
  type = map(object({
    spark_version           = string
    node_type_id            = string
    autotermination_minutes = optional(number, 30)
    min_workers             = optional(number, 1)
    max_workers             = optional(number, 4)
    data_security_mode      = optional(string, "USER_ISOLATION") # UC-compatible shared access
    single_user_name        = optional(string)
    policy_key              = optional(string)
    spark_conf              = optional(map(string), {})
    custom_tags             = optional(map(string), {})
  }))
  default = {}
}

variable "sql_warehouses" {
  description = "SQL warehouses keyed by name."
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
