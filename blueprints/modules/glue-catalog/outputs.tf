output "bronze_database_name" {
  value = aws_glue_catalog_database.bronze.name
}

output "gold_views_database_name" {
  value = aws_glue_catalog_database.gold_views.name
}

output "database_names" {
  value = [
    aws_glue_catalog_database.bronze.name,
    aws_glue_catalog_database.gold_views.name,
  ]
}
