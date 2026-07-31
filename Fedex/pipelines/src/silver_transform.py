# Databricks notebook source
# Silver transformation (starter): cleanse / standardize Bronze -> Silver. The concrete
# business rules and source-to-target mappings (STTMs) are provided by FedEx SMEs (SOW).
# Placeholder logic: dedupe. Add DQ expectations / standardization per the approved design.
dbutils.widgets.text("data_product", "customer_360")
dbutils.widgets.text("inbound_catalog", "dw2_inbound_dev")
dbutils.widgets.text("curated_catalog", "dw2_curated_dev")

dp = dbutils.widgets.get("data_product")
inbound = dbutils.widgets.get("inbound_catalog")
curated = dbutils.widgets.get("curated_catalog")

bronze_table = f"{inbound}.bronze_{dp}.raw"
silver_table = f"{curated}.silver_{dp}.standardized"

df = spark.read.table(bronze_table).dropDuplicates()
# TODO: apply SME-defined transformation rules and data-quality checks here.
df.write.mode("overwrite").option("overwriteSchema", "true").saveAsTable(silver_table)
print(f"Silver written to {silver_table}")
