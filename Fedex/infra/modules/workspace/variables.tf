variable "workspace_name" {
  type        = string
  description = "Name of the Databricks workspace (e.g. dataworks2-dev)."
}

variable "resource_group_name" {
  type        = string
  description = "Existing Azure resource group for the workspace. FedEx-provided."
}

variable "location" {
  type        = string
  description = "Azure region (single US region per SOW), e.g. eastus2."
}

variable "managed_resource_group_name" {
  type        = string
  description = "Name for the Databricks-managed resource group created alongside the workspace."
}

variable "sku" {
  type        = string
  default     = "premium"
  description = "Workspace SKU. Must be 'premium' for Unity Catalog / RBAC / RLS / Delta Sharing."

  validation {
    condition     = var.sku == "premium"
    error_message = "SKU must be 'premium' to support Unity Catalog, RBAC, RLS/ABAC and Delta Sharing."
  }
}

variable "tags" {
  type        = map(string)
  default     = {}
  description = "Resource tags applied to the workspace."
}

# ---------------------------------------------------------------------------
# FedEx-provided networking inputs (VNet injection). Placeholders until client env.
# These objects are created by the FedEx infrastructure team (out of scope).
# ---------------------------------------------------------------------------
variable "enable_vnet_injection" {
  type        = bool
  default     = true
  description = "If true, inject the workspace into the FedEx-provided VNet/subnets below."
}

variable "no_public_ip" {
  type        = bool
  default     = true
  description = "Enable Secure Cluster Connectivity (no public IP on cluster nodes)."
}

variable "virtual_network_id" {
  type        = string
  default     = null
  description = "FedEx-provided VNet resource ID for VNet injection."
}

variable "public_subnet_name" {
  type        = string
  default     = null
  description = "FedEx-provided host (public) subnet name."
}

variable "private_subnet_name" {
  type        = string
  default     = null
  description = "FedEx-provided container (private) subnet name."
}

variable "public_subnet_nsg_association_id" {
  type        = string
  default     = null
  description = "FedEx-provided NSG association ID for the public subnet."
}

variable "private_subnet_nsg_association_id" {
  type        = string
  default     = null
  description = "FedEx-provided NSG association ID for the private subnet."
}
