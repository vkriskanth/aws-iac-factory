output "bronze_resource_arn" {
  value = aws_lakeformation_resource.bronze.arn
}

output "lf_tag_key" {
  value = aws_lakeformation_lf_tag.layer.key
}
