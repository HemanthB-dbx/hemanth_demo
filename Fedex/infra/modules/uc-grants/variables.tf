variable "catalog_grants" {
  description = "Map of catalog name -> list of {principal, privileges}."
  type        = map(list(object({ principal = string, privileges = list(string) })))
  default     = {}
}

variable "schema_grants" {
  description = "Map of 'catalog.schema' -> list of {principal, privileges}."
  type        = map(list(object({ principal = string, privileges = list(string) })))
  default     = {}
}

variable "volume_grants" {
  description = "Map of 'catalog.schema.volume' -> list of {principal, privileges}."
  type        = map(list(object({ principal = string, privileges = list(string) })))
  default     = {}
}

variable "external_location_grants" {
  description = "Map of external location name -> list of {principal, privileges}."
  type        = map(list(object({ principal = string, privileges = list(string) })))
  default     = {}
}

variable "storage_credential_grants" {
  description = "Map of storage credential name -> list of {principal, privileges}."
  type        = map(list(object({ principal = string, privileges = list(string) })))
  default     = {}
}
