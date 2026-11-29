"""Silver -> Gold ETL (AWS Glue 6.0, PySpark + Apache Iceberg on S3 Tables).

Reads a curated silver Iceberg table and writes an aggregated gold Iceberg
table in the gold S3 Tables namespace. Gold may alternatively be exposed as
Athena views (see the athena module / Round 5).

Job arguments:
  --TABLE_BUCKET_ARN   ARN of the S3 Tables table bucket
  --SOURCE_NAMESPACE   silver namespace to read
  --TARGET_NAMESPACE   gold namespace to write
"""
import sys

from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from pyspark.sql import functions as F

args = getResolvedOptions(
    sys.argv,
    ["JOB_NAME", "TABLE_BUCKET_ARN", "SOURCE_NAMESPACE", "TARGET_NAMESPACE"],
)

CATALOG = "s3tablesbucket"
SOURCE_TABLE = f"{CATALOG}.{args['SOURCE_NAMESPACE']}.events"
TARGET_TABLE = f"{CATALOG}.{args['TARGET_NAMESPACE']}.events_daily"

sc = SparkContext()
glue_context = GlueContext(sc)
spark = glue_context.spark_session

spark.conf.set("spark.sql.catalog." + CATALOG, "org.apache.iceberg.spark.SparkCatalog")
spark.conf.set(
    f"spark.sql.catalog.{CATALOG}.catalog-impl",
    "software.amazon.s3tables.iceberg.S3TablesCatalog",
)
spark.conf.set(f"spark.sql.catalog.{CATALOG}.warehouse", args["TABLE_BUCKET_ARN"])
spark.conf.set(
    "spark.sql.extensions",
    "org.apache.iceberg.spark.extensions.IcebergSparkSessionExtensions",
)

job = Job(glue_context)
job.init(args["JOB_NAME"], args)

silver = spark.read.table(SOURCE_TABLE)

# Example aggregation — replace with the real gold business logic.
gold = (
    silver.withColumn("event_date", F.to_date("ingested_at"))
    .groupBy("event_date")
    .agg(F.count(F.lit(1)).alias("event_count"))
)

spark.sql(f"CREATE NAMESPACE IF NOT EXISTS {CATALOG}.{args['TARGET_NAMESPACE']}")
(
    gold.writeTo(TARGET_TABLE)
    .using("iceberg")
    .tableProperty("format-version", "2")
    .createOrReplace()
)

job.commit()
