# --- Round 2: storage layers -------------------------------------------------

# Bronze (raw) + operational general-purpose buckets.
module "bronze_bucket" {
  source      = "../../modules/s3-secure-bucket"
  bucket_name = local.bucket_names.bronze
  kms_key_arn = module.kms.key_arns["data"]
  tags        = merge(local.common_tags, { Layer = "bronze" })
}

module "athena_results_bucket" {
  source          = "../../modules/s3-secure-bucket"
  bucket_name     = local.bucket_names.athena_results
  kms_key_arn     = module.kms.key_arns["data"]
  expiration_days = 30 # query results are transient
  tags            = merge(local.common_tags, { Purpose = "athena-results" })
}

module "glue_assets_bucket" {
  source      = "../../modules/s3-secure-bucket"
  bucket_name = local.bucket_names.glue_assets
  kms_key_arn = module.kms.key_arns["data"]
  tags        = merge(local.common_tags, { Purpose = "glue-assets" })
}

module "logs_bucket" {
  source      = "../../modules/s3-secure-bucket"
  bucket_name = local.bucket_names.logs
  kms_key_arn = module.kms.key_arns["logs"]
  tags        = merge(local.common_tags, { Purpose = "logs" })
}

# Silver + gold: managed Iceberg via S3 Tables.
module "silver_tables" {
  source            = "../../modules/s3-tables"
  table_bucket_name = local.silver_table_bucket_name
  namespaces        = ["silver", "gold"]
  kms_key_arn       = module.kms.key_arns["data"]
}
