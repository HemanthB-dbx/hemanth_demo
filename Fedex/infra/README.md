# DataWorks 2.0 — Terraform

Reusable Terraform for the FedEx DataWorks 2.0 governed data platform on **Azure Databricks**.
Covers workspace provisioning (M1.2), supporting compute + workspace objects (M1.2), and the
Unity Catalog metastore / catalogs / schemas / grants / identity (M1.3, M1.4).

> **Scope boundary:** All Azure networking and infrastructure (VNet, subnets, NSGs, Private
> Link, ADLS Gen2 storage accounts/containers, Access Connector, state storage account,
> service principals, secrets) are **provided by the FedEx infrastructure team** and are
> **out of scope** per the SOW. This codebase *consumes* them as input variables. Every such
> value is a `REPLACE_ME` placeholder in the `*.tfvars.example` / `backend.hcl.example` files —
> replace them when you move into the client environment.

## Layout

This project lives under `Fedex/infra/` in the repo so the repository root stays free for
other content (additional `Fedex/<...>` subfolders, other top-level projects, etc.).

```
Fedex/infra/
├── modules/                     # reusable, parameterized building blocks (no hardcoded values)
│   ├── workspace/               # azurerm_databricks_workspace (Premium, VNet-injected)
│   ├── workspace-objects/       # directories/folders + permissions
│   ├── compute/                 # cluster policies, clusters, SQL warehouses
│   ├── identity/                # account groups, service principals, memberships
│   ├── uc-metastore/            # metastore + workspace assignment
│   ├── uc-storage/              # storage credentials + external locations
│   ├── uc-catalog/              # catalogs + schemas + volumes (Zone x Environment)
│   └── uc-grants/               # RBAC grants across UC securables
└── environments/
    ├── 10-workspace/            # LAYER 10: creates the workspace (azurerm)
    └── 20-platform/             # LAYER 20: UC + identity + compute + grants (databricks)
```

### Why two layers?
The workspace-scoped `databricks` provider needs the workspace URL, which only exists after the
workspace is created. Splitting into **10-workspace** (creates the workspace) and **20-platform**
(everything inside it) avoids the "provider configuration not known until apply" problem and lets
you run a clean single `apply` per layer. If **FedEx provisions the workspace themselves**, skip
layer 10 and set `databricks_workspace_url` / `databricks_workspace_numeric_id` in layer 20 directly.

## FedEx-provided inputs (placeholders to replace)

| Placeholder | Where | Owner |
|---|---|---|
| `azure_subscription_id`, `resource_group_name` | 10-workspace tfvars | FedEx infra |
| `virtual_network_id`, `*_subnet_name`, `*_nsg_association_id` | 10-workspace tfvars | FedEx networking |
| `databricks_account_id` | 20-platform tfvars | FedEx / Databricks admin |
| `access_connector_id` (in `storage_credentials`) | 20-platform tfvars | FedEx infra |
| ADLS URLs `abfss://…@<account>.dfs.core.windows.net/…` | 20-platform tfvars | FedEx infra |
| `application_id` for service principals | 20-platform tfvars | FedEx identity (Entra) |
| Backend state `storage_account_name` / `resource_group_name` | `backend-<env>.hcl` | FedEx infra |

## Prerequisites
- Terraform >= 1.5, providers: `hashicorp/azurerm` >= 3.75, `databricks/databricks` >= 1.50.
- Azure auth for the runner (service principal via `ARM_CLIENT_ID`/`ARM_CLIENT_SECRET`/`ARM_TENANT_ID`/`ARM_SUBSCRIPTION_ID`, or `az login`). The SP needs Contributor on the RG and Databricks **account admin** for account-level resources (metastore, groups). **Never commit secrets.**
- An Azure Storage account for remote state (FedEx-provided).

## Deploy (per environment)

```bash
# --- Layer 10: workspace ---
cd environments/10-workspace
cp terraform.tfvars.example dev.tfvars          # then replace REPLACE_ME values
cp backend.hcl.example backend-dev.hcl          # then replace REPLACE_ME values
terraform init -backend-config=backend-dev.hcl
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
terraform output                                # copy workspace_url + workspace_numeric_id

# --- Layer 20: platform ---
cd ../20-platform
cp terraform.tfvars.example dev.tfvars          # paste workspace_url/id + replace REPLACE_ME
cp backend.hcl.example backend-dev.hcl
terraform init -backend-config=backend-dev.hcl
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

Repeat for `test` / `prod` with `test.tfvars` + `backend-test.hcl`, etc. The code is identical
across environments — only the tfvars and backend config change (the reusable framework required
by M1.2/M1.4).

## Unity Catalog design (Zone × Environment)
Catalogs map to the functional zones called out in M1.3 — **inbound, curated, outbound, shared,
reference** — one set per environment (`dw2_<zone>_<env>`). Schemas hold each data product's
medallion layer (`bronze_<product>`, `silver_<product>`, `gold_<product>`). The example tfvars
wires the three reference products: `customer_360`, `shipment_events`, `network_ops`.

Multi-tenant isolation within shared Gold tables (M2.5) is implemented as **row filters / ABAC
policies + grants** on the `dw2_outbound_*` tables — those SQL policy functions are applied by the
data pipelines (DABs), while this Terraform manages the underlying groups and grants.

## Out of scope for this codebase (handled elsewhere)
- Ingestion / medallion pipelines and the config-driven framework (M2.1/M2.2) → Python/Spark + **DABs**, not Terraform.
- Delta Sharing consumption of Atlas Gold (M1.1) → provider-side share/recipient is Atlas; consumer catalog-from-share is validated/created in M1.1 (may need a SQL step).
- Lakebase sync (M2.6), BI/dashboards, app development.

## Validation note
`terraform init/validate/plan` require access to the Terraform provider registry and the live
Azure/Databricks environment, so run them **in the FedEx environment** (M1.2/M1.4 step 6). Run
`terraform fmt -recursive` before committing.
