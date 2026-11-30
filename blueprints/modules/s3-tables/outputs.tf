output "table_bucket_arn" {
  value = aws_s3tables_table_bucket.this.arn
}

output "table_bucket_name" {
  value = aws_s3tables_table_bucket.this.name
}

output "namespaces" {
  description = "Map of namespace name => namespace resource id"
  value       = { for k, v in aws_s3tables_namespace.this : k => v.namespace }
}
