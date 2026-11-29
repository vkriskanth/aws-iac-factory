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

  # Grant the Glue job role plus any extra analyst principals LF data access.
  data_access_principals = concat([module.glue_etl.glue_role_arn], var.lake_formation_principals)
}
