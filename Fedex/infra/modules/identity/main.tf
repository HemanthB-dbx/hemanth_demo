terraform {
  required_version = ">= 1.5"
  required_providers {
    databricks = {
      source                = "databricks/databricks"
      version               = ">= 1.50"
      configuration_aliases = [databricks.accounts]
    }
  }
}

# Account-level groups and service principals for the producer/consumer RBAC model.
#
# SCOPE NOTE: End-user identities are managed in Entra ID and synced via SCIM
# (out of scope beyond UC integration per SOW). This module creates account GROUPS and
# SERVICE PRINCIPALS and wires SP-to-group membership. Assigning human users into these
# groups is done through Entra/SCIM by the FedEx identity team.
resource "databricks_group" "this" {
  provider             = databricks.accounts
  for_each             = var.groups
  display_name         = each.value.display_name
  allow_cluster_create = each.value.allow_cluster_create
}

resource "databricks_service_principal" "this" {
  provider       = databricks.accounts
  for_each       = var.service_principals
  display_name   = each.value.display_name
  application_id = each.value.application_id # optional: existing Entra app (client) ID
}

locals {
  # Flatten SP -> group memberships into "sp_key:group_key" pairs.
  sp_group_pairs = merge([
    for sp_key, sp in var.service_principals : {
      for g in sp.member_of : "${sp_key}:${g}" => { sp = sp_key, group = g }
    }
  ]...)
}

resource "databricks_group_member" "sp_membership" {
  provider  = databricks.accounts
  for_each  = local.sp_group_pairs
  group_id  = databricks_group.this[each.value.group].id
  member_id = databricks_service_principal.this[each.value.sp].id
}
