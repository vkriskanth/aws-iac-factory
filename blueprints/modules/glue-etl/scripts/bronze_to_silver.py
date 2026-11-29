"""Bronze -> Silver ETL (AWS Glue 6.0, PySpark + Apache Iceberg on S3 Tables).

Reads raw files from the bronze general-purpose bucket, applies light cleansing
and typing, and writes/merges into a managed Iceberg table in the silver S3
Tables namespace.

Job arguments (see the Terraform glue-etl module default_arguments):
  --BRONZE_PATH        s3:// path to raw bronze data
  --TABLE_BUCKET_ARN   ARN of the silver S3 Tables table bucket
  --TARGET_NAMESPACE   S3 Tables namespace to write (e.g. "silver")
  --datalake-formats   iceberg (enables the Iceberg runtime in Glue)
"""
import sys

from awsglue.context import GlueContext
from awsglue.job import Job
from awsglue.utils import getResolvedOptions
from pyspark.context import SparkContext
from pyspark.sql import functions as F

args = getResolvedOptions(
    sys.argv,
    ["JOB_NAME", "BRONZE_PATH", "TABLE_BUCKET_ARN", "TARGET_NAMESPACE"],
)

CATALOG = "s3tablesbucket"
TARGET_TABLE = f"{CATALOG}.{args['TARGET_NAMESPACE']}.events"

# Configure the Iceberg S3 Tables catalog. In Glue 6.0 the S3 Tables catalog
# implementation is on the classpath when --datalake-formats=iceberg is set.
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

# --- Read bronze -----------------------------------------------------------
# Adjust format/options to match the real bronze layout (parquet/json/csv).
bronze = (
    spark.read.option("recursiveFileLookup", "true")
    .parquet(args["BRONZE_PATH"])
)

# --- Transform -------------------------------------------------------------
silver = (
    bronze.dropDuplicates()
    .withColumn("ingested_at", F.current_timestamp())
)

# --- Write/merge to the silver Iceberg table -------------------------------
spark.sql(
    f"CREATE NAMESPACE IF NOT EXISTS {CATALOG}.{args['TARGET_NAMESPACE']}"
)
(
    silver.writeTo(TARGET_TABLE)
    .using("iceberg")
    .tableProperty("format-version", "2")
    .createOrReplace()
)

job.commit()
