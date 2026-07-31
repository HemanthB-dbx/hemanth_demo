variable "create_metastore" {
  type        = bool
  default     = true
  description = "Create a new metastore. Set false to reuse an existing regional metastore."
}

variable "existing_metastore_id" {
  type        = string
  default     = null
  description = "Existing metastore ID to reuse when create_metastore = false."
}

variable "metastore_name" {
  type        = string
  description = "Metastore name, e.g. dataworks2-us."
}

variable "region" {
  type        = string
  description = "Azure region of the metastore (single US region per SOW)."
}

variable "owner" {
  type        = string
  default     = null
  description = "Account-level group that owns the metastore (e.g. dw2-platform-admins)."
}

variable "force_destroy" {
  type        = bool
  default     = false
  description = "Allow destroying the metastore even if it contains catalogs. Keep false in prod."
}

variable "workspace_ids" {
  type        = list(string)
  description = "Databricks numeric workspace IDs to assign to this metastore."
}
