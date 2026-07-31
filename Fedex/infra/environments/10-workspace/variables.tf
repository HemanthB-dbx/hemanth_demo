variable "environment" {
  type        = string
  description = "Environment name: dev | test | prod."
}

variable "azure_subscription_id" {
  type        = string
  description = "Azure subscription ID. FedEx-provided."
}

variable "workspace_name" {
  type        = string
  description = "Databricks workspace name."
}

variable "resource_group_name" {
  type        = string
  description = "Existing Azure resource group. FedEx-provided."
}

variable "location" {
  type        = string
  description = "Azure region (single US region), e.g. eastus2."
}

variable "managed_resource_group_name" {
  type        = string
  description = "Name for the Databricks-managed resource group."
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Tags applied to the workspace."
}

# --- FedEx networking placeholders (VNet injection) ---
variable "enable_vnet_injection" {
  type    = bool
  default = true
}
variable "virtual_network_id" {
  type        = string
  default     = null
  description = "FedEx-provided VNet resource ID."
}
variable "public_subnet_name" {
  type        = string
  default     = null
  description = "FedEx-provided host subnet name."
}
variable "private_subnet_name" {
  type        = string
  default     = null
  description = "FedEx-provided container subnet name."
}
variable "public_subnet_nsg_association_id" {
  type        = string
  default     = null
  description = "FedEx-provided public subnet NSG association ID."
}
variable "private_subnet_nsg_association_id" {
  type        = string
  default     = null
  description = "FedEx-provided private subnet NSG association ID."
}
