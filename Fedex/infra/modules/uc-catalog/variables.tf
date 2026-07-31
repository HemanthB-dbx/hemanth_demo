variable "metastore_id" {
  type        = string
  description = "Metastore ID (from the uc-metastore module)."
}

variable "catalogs" {
  description = <<-EOT
    Zone x Environment catalog definitions. Each catalog contains schemas (one per data
    product/layer), and schemas may contain volumes (e.g. inbound landing zones for
    SFTP/batch/customer files). storage_root should be an external location URL from the
    uc-storage module (or null to use the metastore default managed storage).
  EOT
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
        volume_type      = optional(string, "MANAGED") # MANAGED or EXTERNAL
        storage_location = optional(string)            # required for EXTERNAL volumes
        comment          = optional(string, "")
      })), {})
    }))
  }))
  default = {}
}
