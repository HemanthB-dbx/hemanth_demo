# Delta Sharing — Atlas Gold consumption (consumer side)

Mounts **Atlas Gold** datasets into the DataWorks 2.0 metastore via Databricks-to-Databricks
(D2D) Delta Sharing, then manages read-only grants as code. Atlas is the **producer** (out of
scope to change per SOW); this folder is the **consumer** side.

> Kept separate from `../infra` because it depends on a cross-team handshake with Atlas and,
> per M1.1, the consumption mechanism (Delta Sharing vs scheduled copy vs batch sync) is still
> to be confirmed. If a non-sharing mechanism is chosen, replace this folder accordingly.

## Flow

1. `terraform apply` → read `consumer_metastore_sharing_id` output.
2. Hand that global metastore ID to the **Atlas team**; they create a recipient + share and grant it.
3. Run `sql/create_catalog_from_share.sql` once to mount the share as catalog `atlas_gold`.
4. Set `shared_catalog_name = "atlas_gold"` in your tfvars and re-apply → grants managed as code.

## Why the SQL step?
The Databricks Terraform provider exposes producer-side sharing resources but **no first-class
"create catalog from share"** resource on the consumer side, so that one-time DDL runs out-of-band.
Everything else (discovery, grants) is Terraform/SQL. Validate provider support in M1.1.

## Usage
```bash
cp terraform.tfvars.example dev.tfvars   # replace REPLACE_ME
terraform init
terraform apply -var-file=dev.tfvars
```
(Requires Terraform registry + live workspace access — run in the FedEx environment.)
