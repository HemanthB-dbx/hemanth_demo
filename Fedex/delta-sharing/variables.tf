variable "databricks_workspace_url" {
  type        = string
  description = "Consumer (DataWorks 2.0) workspace URL. From infra layer 10 output workspace_url."
}

variable "shared_catalog_name" {
  type        = string
  default     = null
  description = <<-EOT
    Name of the catalog created FROM the Atlas Gold share (see sql/create_catalog_from_share.sql).
    Leave null on the first apply (before the catalog exists); set it once the catalog has been
    mounted so Terraform can manage grants on it.
  EOT
}

variable "consumer_grants" {
  description = "Grants applied to the mounted Atlas Gold catalog (read-only consumption)."
  type        = list(object({ principal = string, privileges = list(string) }))
  default     = []
}
