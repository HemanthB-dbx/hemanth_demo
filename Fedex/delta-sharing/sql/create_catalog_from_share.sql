-- One-time DDL to mount the Atlas Gold Delta Share as a read-only catalog.
-- Run in a SQL editor / notebook / `databricks sql` AFTER the Atlas (producer) team has:
--   1) created a RECIPIENT targeting this metastore's global_metastore_id
--      (see: terraform output consumer_metastore_sharing_id)
--   2) created a SHARE containing the Atlas Gold tables
--   3) granted the SHARE to that recipient
--
-- Inspect what is visible to this consumer:
--   SHOW PROVIDERS;
--   SHOW SHARES IN PROVIDER `<ATLAS_PROVIDER_NAME>`;

CREATE CATALOG IF NOT EXISTS atlas_gold
  USING SHARE `<ATLAS_PROVIDER_NAME>`.`<ATLAS_GOLD_SHARE_NAME>`;

COMMENT ON CATALOG atlas_gold IS
  'Read-only Atlas Gold datasets consumed via Databricks-to-Databricks Delta Sharing';

-- After the catalog exists, set shared_catalog_name = "atlas_gold" in the tfvars and
-- re-apply Terraform so grants are managed as code (main.tf: databricks_grants.shared_catalog).
