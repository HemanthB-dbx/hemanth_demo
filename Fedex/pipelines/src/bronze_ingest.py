# Databricks notebook source
# Bronze ingestion (starter). Lands raw source data into a bronze Delta table with audit
# columns. This is a placeholder for the config-driven ingestion framework (SOW M2.1) that
# will replace the hardcoded Auto Loader call below with metadata-driven configuration.
from pyspark.sql import functions as F

dbutils.widgets.text("data_product", "customer_360")
dbutils.widgets.text("inbound_catalog", "dw2_inbound_dev")

data_product = dbutils.widgets.get("data_product")
inbound_catalog = dbutils.widgets.get("inbound_catalog")

bronze_schema = f"bronze_{data_product}"
landing_path = f"/Volumes/{inbound_catalog}/{bronze_schema}/landing"
bronze_table = f"{inbound_catalog}.{bronze_schema}.raw"

df = (
    spark.readStream.format("cloudFiles")
    .option("cloudFiles.format", "json")
    .option("cloudFiles.schemaLocation", f"{landing_path}/_schema")
    .load(landing_path)
    .withColumn("_ingested_at", F.current_timestamp())
    .withColumn("_source_file", F.col("_metadata.file_path"))
)

(
    df.writeStream.format("delta")
    .option("checkpointLocation", f"{landing_path}/_checkpoint")
    .trigger(availableNow=True)
    .toTable(bronze_table)
)
print(f"Bronze written to {bronze_table}")
