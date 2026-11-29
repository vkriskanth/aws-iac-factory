# --- Round 3: Glue Data Catalog + Lake Formation ----------------------------

module "glue_catalog" {
  source = "../../modules/glue-catalog"

  db_prefix           = var.name_prefix
  bronze_location_uri = "s3://${module.bronze_bucket.bucket_id}/"
  tags                = local.common_tags
}

module "lake_formation" {
  source = "../../modules/lake-formation"

  bronze_bucket_arn = module.bronze_bucket.bucket_arn
  grant_databases   = module.glue_catalog.database_names

  # Producers (the Glue job role) get write/DB-level grants on bronze.
  data_access_principals = [module.glue_etl.glue_role_arn]

  # Query side (analyst roles) gets read grants on the Glue catalog DBs and the
  # federated silver/gold S3 Tables catalog.
  query_principals    = var.lake_formation_principals
  bronze_database     = module.glue_catalog.bronze_database_name
  gold_views_database = module.glue_catalog.gold_views_database_name

  # S3 Tables federated catalog (created in bootstrap) — register with LF here.
  s3tables_resource_arn    = "arn:${data.aws_partition.current.partition}:s3tables:${data.aws_region.current.name}:${local.account_id}:bucket/*"
  silver_table_bucket_name = module.silver_tables.table_bucket_name
  silver_namespaces        = ["silver", "gold"]
  account_id               = local.account_id
}
