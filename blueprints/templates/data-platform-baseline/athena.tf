# --- Round 5: Athena ---------------------------------------------------------

module "athena" {
  source = "../../modules/athena"

  name_prefix              = var.name_prefix
  results_bucket           = module.athena_results_bucket.bucket_id
  kms_key_arn              = module.kms.key_arns["data"]
  gold_views_database      = module.glue_catalog.gold_views_database_name
  silver_table_bucket_name = module.silver_tables.table_bucket_name

  tags = local.common_tags
}
