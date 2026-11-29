output "bronze_resource_arn" {
  value = aws_lakeformation_resource.bronze.arn
}

output "s3tables_federated_resource_arn" {
  description = "ARN of the S3 Tables resource registered with Lake Formation (null if federation disabled)"
  value       = try(aws_lakeformation_resource.s3tables[0].arn, null)
}

output "federated_catalog_id" {
  description = "Federated Glue catalog_id used for silver/gold LF grants (null if federation disabled)"
  value       = local.federated_catalog_id
}
