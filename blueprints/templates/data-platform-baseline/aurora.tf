# --- Round 6: Aurora PostgreSQL Serverless v2 (pgvector) ---

module "rds_aurora" {
  source = "../../modules/rds-aurora"

  name_prefix          = var.name_prefix
  vpc_id               = module.vpc.vpc_id
  db_subnet_group_name = module.vpc.db_subnet_group_name
  database_name        = var.aurora_database_name
  engine_version       = var.aurora_engine_version
  min_acu              = var.aurora_min_acu
  max_acu              = var.aurora_max_acu
  kms_key_arn          = module.kms.key_arns["secrets"]

  tags = local.common_tags
}
