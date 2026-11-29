output "key_arns" {
  description = "Map of logical key name => CMK ARN"
  value       = { for k, v in aws_kms_key.this : k => v.arn }
}

output "key_ids" {
  description = "Map of logical key name => CMK key id"
  value       = { for k, v in aws_kms_key.this : k => v.key_id }
}

output "alias_names" {
  description = "Map of logical key name => alias name"
  value       = { for k, v in aws_kms_alias.this : k => v.name }
}
