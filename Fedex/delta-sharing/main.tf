# Delta Sharing consumption of Atlas Gold (CONSUMER side = DataWorks 2.0).
#
# Direction: Atlas is the PRODUCER (out of scope to change per SOW); DataWorks 2.0 is the
# CONSUMER. This uses Databricks-to-Databricks (D2D) Delta Sharing.
#
# Handshake:
#   1) Output `consumer_metastore_sharing_id` below and give it to the Atlas team.
#   2) Atlas creates a RECIPIENT targeting that ID, a SHARE with the Atlas Gold tables, and
#      grants the share to the recipient.
#   3) Run sql/create_catalog_from_share.sql once to mount the share as a read-only catalog
#      (the databricks TF provider has no first-class "catalog from share" resource, so this
#      one-time DDL runs out-of-band via SQL editor / notebook / CLI). See M1.1 "validate
#      feature support" — if D2D sharing is not chosen, this folder is replaced by the agreed
#      mechanism (scheduled copy / batch sync).
#   4) Set var.shared_catalog_name and re-apply so Terraform manages grants below.

data "databricks_current_metastore" "this" {}

# Grants on the mounted Atlas Gold catalog (only after it exists).
resource "databricks_grants" "shared_catalog" {
  count   = var.shared_catalog_name != null ? 1 : 0
  catalog = var.shared_catalog_name

  dynamic "grant" {
    for_each = var.consumer_grants
    content {
      principal  = grant.value.principal
      privileges = grant.value.privileges
    }
  }
}
