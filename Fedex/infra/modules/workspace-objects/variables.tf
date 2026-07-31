variable "directories" {
  description = "Workspace directory paths to create, e.g. /DataWorks2/customer-360."
  type        = list(string)
  default     = []
}

variable "directory_permissions" {
  description = <<-EOT
    Map of directory path -> list of ACL entries. Each entry sets one principal's
    permission_level (CAN_READ, CAN_RUN, CAN_EDIT, CAN_MANAGE). Provide exactly one of
    group_name or service_principal_name per entry.
  EOT
  type = map(list(object({
    group_name             = optional(string)
    service_principal_name = optional(string)
    permission_level       = string
  })))
  default = {}
}
