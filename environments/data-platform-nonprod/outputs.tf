output "vpc_id" {
  value = module.platform.vpc_id
}

output "private_subnet_ids" {
  value = module.platform.private_subnet_ids
}

output "kms_key_arns" {
  value = module.platform.kms_key_arns
}

output "ssm_base_path" {
  value = module.platform.ssm_base_path
}
