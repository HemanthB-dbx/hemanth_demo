# DataWorks 2.0 — Pipelines (Databricks Asset Bundle)

Ingestion + medallion (Bronze → Silver → Gold) pipelines for the DataWorks 2.0 data products,
packaged as a Databricks Asset Bundle (SOW M2.1/M2.2/M2.3). Kept in its own folder (and, at
scale, its own repo) because it changes frequently and needs only workspace-scoped deploy
credentials — see `../README.md` for the repo-structure rationale.

## Layout
```
pipelines/
├── databricks.yml              # bundle: variables + dev/test/prod targets (catalogs injected per target)
├── resources/
│   └── dataworks2_jobs.yml      # medallion job per data product (bronze -> silver -> gold tasks)
└── src/
    ├── bronze_ingest.py         # raw -> bronze (Auto Loader; placeholder for the config-driven framework)
    ├── silver_transform.py      # bronze -> silver (SME-defined rules / DQ go here)
    └── gold_publish.py          # silver -> gold data product (RLS/ABAC applied on top)
```

## Deploy
```bash
databricks bundle validate -t dev
databricks bundle deploy   -t dev
databricks bundle run customer_360 -t dev
```
Replace the `REPLACE_ME` workspace hosts and service-principal names in `databricks.yml` first.
Requires the Databricks CLI and a reachable workspace, so run in the FedEx environment.

## Notes
- The three data products (customer_360, shipment_events, network_ops) each get their own job;
  the example wires `customer_360`. Duplicate the resource block for the other two.
- Catalog names come from bundle variables per target, so the same code promotes across
  environments unchanged.
- The config-driven ingestion framework (M2.1) plugs in at `src/bronze_ingest.py`; RLS/ABAC
  (M2.5) is applied to the gold tables, with groups/grants managed in `../infra`.
