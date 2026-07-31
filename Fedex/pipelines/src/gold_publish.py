# Databricks notebook source
# Gold publish (starter): build the consumer-ready data product from Silver. Multi-tenant
# row-level security via ABAC (SOW M2.5) is applied as row filters / policies on this Gold
# table; the underlying groups and grants are managed in ../infra (uc-grants).
dbutils.widgets.text("data_product", "customer_360")
dbutils.widgets.text("curated_catalog", "dw2_curated_dev")
dbutils.widgets.text("outbound_catalog", "dw2_outbound_dev")

dp = dbutils.widgets.get("data_product")
curated = dbutils.widgets.get("curated_catalog")
outbound = dbutils.widgets.get("outbound_catalog")

silver_table = f"{curated}.silver_{dp}.standardized"
gold_table = f"{outbound}.gold_{dp}.published"

df = spark.read.table(silver_table)
# TODO: business aggregations / joins to produce the governed gold data product.
df.write.mode("overwrite").option("overwriteSchema", "true").saveAsTable(gold_table)
print(f"Gold data product written to {gold_table}")
