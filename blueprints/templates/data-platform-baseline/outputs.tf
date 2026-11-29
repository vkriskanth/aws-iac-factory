output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "db_subnet_group_name" {
  value = module.vpc.db_subnet_group_name
}

output "kms_key_arns" {
  value = module.kms.key_arns
}

output "ssm_base_path" {
  value = local.ssm_base
}

output "bronze_bucket" {
  value = module.bronze_bucket.bucket_id
}

output "glue_assets_bucket" {
  value = module.glue_assets_bucket.bucket_id
}

output "athena_results_bucket" {
  value = module.athena_results_bucket.bucket_id
}

output "silver_table_bucket_arn" {
  value = module.silver_tables.table_bucket_arn
}

output "athena_workgroup" {
  value = module.athena.workgroup_name
}

output "glue_jobs" {
  value = [module.glue_etl.bronze_to_silver_job, module.glue_etl.silver_to_gold_job]
}

output "aurora_endpoint" {
  value = module.rds_aurora.cluster_endpoint
}

output "aurora_secret_arn" {
  value = module.rds_aurora.master_user_secret_arn
}
