variable "owner" {
  type        = string
  default     = null
  description = "Account group that owns the storage credentials / external locations."
}

variable "storage_credentials" {
  description = "UC storage credentials keyed by name. access_connector_id is FedEx-provided."
  type = map(object({
    access_connector_id = string           # FedEx-provided Databricks Access Connector resource ID
    managed_identity_id = optional(string) # optional user-assigned managed identity resource ID
    comment             = optional(string, "")
  }))
  default = {}
}

variable "external_locations" {
  description = "UC external locations keyed by name. url points at FedEx-provided ADLS containers."
  type = map(object({
    url             = string # abfss://<container>@<account>.dfs.core.windows.net/<path>
    credential_key  = string # key into var.storage_credentials
    comment         = optional(string, "")
    read_only       = optional(bool, false)
    skip_validation = optional(bool, false)
  }))
  default = {}
}
