# --- Round 4: Glue ETL -------------------------------------------------------

module "glue_etl" {
  source = "../../modules/glue-etl"

  name_prefix             = var.name_prefix
  scripts_bucket          = module.glue_assets_bucket.bucket_id
  bronze_bucket           = module.bronze_bucket.bucket_id
  silver_table_bucket_arn = module.silver_tables.table_bucket_arn
  silver_namespace        = "silver"
  gold_namespace          = "gold"
  kms_key_arn             = module.kms.key_arns["data"]

  # Aurora JDBC connection so jobs can read/write the vector store.
  connections = [aws_glue_connection.aurora.name]

  tags = local.common_tags
}
