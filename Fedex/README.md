# FedEx DataWorks 2.0

Delivery artifacts for the FedEx DataWorks 2.0 governed data platform on Azure Databricks.

## Folders

| Folder | What it is | Language / tool | Lifecycle & owner |
|---|---|---|---|
| [`infra/`](./infra) | Platform provisioning: workspace, Unity Catalog (metastore, catalogs, schemas, grants), identity, compute. | Terraform (`azurerm` + `databricks`) | Changes rarely; **platform / infra team**. Needs cloud + account-admin creds. |
| [`delta-sharing/`](./delta-sharing) | Consumption of **Atlas Gold** datasets via Databricks-to-Databricks Delta Sharing (consumer side). | Terraform + SQL | Changes rarely; platform team. Coordinates with the Atlas (producer) team. |
| [`pipelines/`](./pipelines) | Ingestion + medallion (Bronze/Silver/Gold) pipelines for the data products. | Databricks Asset Bundle (DAB) | Changes often; **data engineering team**. Needs only workspace-scoped deploy creds. |

Add future work as new sibling folders (e.g. `Fedex/<other>/`) so this repo can be reused.

## One repo or many? (recommendation)

**In a mature/enterprise setup these are usually SEPARATE repositories**, primarily splitting
**infra (Terraform)** from **application/pipeline code (DABs)**:

- **Different lifecycle & cadence** — infra changes rarely; pipelines change daily.
- **Different owners & permissions** — the infra repo's CI needs cloud + Databricks *account admin*
  credentials (metastore, networking, grants); the pipelines repo's CI needs only *workspace-scoped*
  deploy rights. Keeping them apart limits blast radius: a pipeline PR can never touch the metastore.
- **Different CI/CD gates** — `terraform plan/apply` (with state locking + approvals) vs
  `databricks bundle deploy`.

Typical split: `dataworks2-infra` (this `infra/` + `delta-sharing/`) and `dataworks2-pipelines`
(this `pipelines/`). Delta Sharing consumption is platform/UC setup, so it lives WITH infra.

**A monorepo (this `Fedex/` layout) is a reasonable choice when**: a single small team owns
everything, you want atomic cross-cutting changes, and you enforce separation with per-folder CI
pipelines + `CODEOWNERS` (e.g. infra team owns `infra/**`, DE team owns `pipelines/**`). It is the
simplest starting point and easy to split later.

**Recommendation for FedEx:** start here as a monorepo for the engagement/demo, but plan to split
`pipelines/` into its own repo once multiple data-engineering teams onboard — that is the point
where separate lifecycles and least-privilege CI credentials start to matter.
