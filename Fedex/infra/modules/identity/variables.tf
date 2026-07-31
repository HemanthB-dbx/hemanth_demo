variable "groups" {
  description = "Account groups keyed by a logical name (used as reference elsewhere)."
  type = map(object({
    display_name         = string
    allow_cluster_create = optional(bool, false)
  }))
  default = {}
}

variable "service_principals" {
  description = "Service principals for automation (pipelines/DABs). member_of references keys in var.groups."
  type = map(object({
    display_name   = string
    application_id = optional(string) # existing Entra app ID; omit to let Databricks generate one
    member_of      = optional(list(string), [])
  }))
  default = {}
}
