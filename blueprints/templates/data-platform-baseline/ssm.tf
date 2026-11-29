# Per-environment configuration published to SSM Parameter Store. These are the
# values that vary between environments and are consumed by Glue jobs, RAG apps,
# and later rounds. tfvars is the input; SSM is the published registry.

locals {
  ssm_parameters = {
    "network/vpc_id"                  = module.vpc.vpc_id
    "network/vpc_cidr"                = module.vpc.vpc_cidr
    "network/private_subnet_ids"      = join(",", module.vpc.private_subnet_ids)
    "network/public_subnet_ids"       = join(",", module.vpc.public_subnet_ids)
    "network/db_subnet_group_name"    = module.vpc.db_subnet_group_name
    "kms/data_key_arn"                = module.kms.key_arns["data"]
    "kms/logs_key_arn"                = module.kms.key_arns["logs"]
    "kms/secrets_key_arn"             = module.kms.key_arns["secrets"]
    "aurora/database_name"            = var.aurora_database_name
    "aurora/min_acu"                  = tostring(var.aurora_min_acu)
    "aurora/max_acu"                  = tostring(var.aurora_max_acu)
    "storage/bronze_bucket"           = module.bronze_bucket.bucket_id
    "storage/athena_results_bucket"   = module.athena_results_bucket.bucket_id
    "storage/glue_assets_bucket"      = module.glue_assets_bucket.bucket_id
    "storage/logs_bucket"             = module.logs_bucket.bucket_id
    "storage/silver_table_bucket_arn" = module.silver_tables.table_bucket_arn
    "catalog/bronze_database"         = module.glue_catalog.bronze_database_name
    "catalog/gold_views_database"     = module.glue_catalog.gold_views_database_name
    "catalog/s3tables_catalog"        = "s3tablescatalog"
    "glue/role_arn"                   = module.glue_etl.glue_role_arn
    "glue/bronze_to_silver_job"       = module.glue_etl.bronze_to_silver_job
    "glue/silver_to_gold_job"         = module.glue_etl.silver_to_gold_job
    "athena/workgroup"                = module.athena.workgroup_name
    "aurora/endpoint"                 = module.rds_aurora.cluster_endpoint
    "aurora/reader_endpoint"          = module.rds_aurora.reader_endpoint
    "aurora/port"                     = tostring(module.rds_aurora.port)
    "aurora/secret_arn"               = module.rds_aurora.master_user_secret_arn
    "aurora/security_group_id"        = module.rds_aurora.security_group_id
  }
}

resource "aws_ssm_parameter" "config" {
  for_each = local.ssm_parameters

  name  = "${local.ssm_base}/${each.key}"
  type  = "String"
  value = each.value
  tags  = local.common_tags
}
