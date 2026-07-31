# Layer 10 - Workspace provisioning (azurerm).
# Kept separate from the platform layer (20) so the workspace exists (and its URL is known)
# before the databricks provider in layer 20 is configured. This avoids the
# "provider config not known until apply" problem on a single-apply design.
#
# If FedEx provisions the workspace themselves, you can SKIP this layer entirely and feed
# the workspace URL / numeric ID directly into layer 20's tfvars.

module "workspace" {
  source = "../../modules/workspace"

  workspace_name              = var.workspace_name
  resource_group_name         = var.resource_group_name
  location                    = var.location
  managed_resource_group_name = var.managed_resource_group_name
  tags                        = var.tags

  enable_vnet_injection            = var.enable_vnet_injection
  virtual_network_id               = var.virtual_network_id
  public_subnet_name               = var.public_subnet_name
  private_subnet_name              = var.private_subnet_name
  public_subnet_nsg_association_id = var.public_subnet_nsg_association_id
  private_subnet_nsg_association_id = var.private_subnet_nsg_association_id
}
