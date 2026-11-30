terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Managed Apache Iceberg storage. S3 Tables handles compaction, snapshot
# expiration, and unreferenced-file cleanup automatically.
resource "aws_s3tables_table_bucket" "this" {
  name = var.table_bucket_name

  # Nested-attribute args (Plugin Framework), assigned with `=`, not blocks.
  encryption_configuration = var.kms_key_arn == null ? null : {
    kms_key_arn   = var.kms_key_arn
    sse_algorithm = "aws:kms"
  }

  maintenance_configuration = {
    iceberg_unreferenced_file_removal = {
      status = "enabled"
      settings = {
        unreferenced_days = var.unreferenced_file_removal_days
        non_current_days  = var.unreferenced_file_removal_days
      }
    }
  }
}

resource "aws_s3tables_namespace" "this" {
  for_each = toset(var.namespaces)

  namespace        = each.value
  table_bucket_arn = aws_s3tables_table_bucket.this.arn
}
