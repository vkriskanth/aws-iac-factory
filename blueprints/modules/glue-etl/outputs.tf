output "glue_role_arn" {
  value = aws_iam_role.glue.arn
}

output "glue_role_name" {
  value = aws_iam_role.glue.name
}

output "bronze_to_silver_job" {
  value = aws_glue_job.bronze_to_silver.name
}

output "silver_to_gold_job" {
  value = aws_glue_job.silver_to_gold.name
}

output "security_configuration" {
  value = aws_glue_security_configuration.this.name
}
