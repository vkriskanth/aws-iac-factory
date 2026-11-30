terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

resource "aws_athena_workgroup" "this" {
  name        = "${var.name_prefix}-wg"
  description = "Data platform analytics workgroup"
  state       = "ENABLED"
  tags        = var.tags

  configuration {
    enforce_workgroup_configuration    = true
    publish_cloudwatch_metrics_enabled = true
    bytes_scanned_cutoff_per_query     = var.bytes_scanned_cutoff > 0 ? var.bytes_scanned_cutoff : null

    result_configuration {
      output_location = "s3://${var.results_bucket}/athena/"

      encryption_configuration {
        encryption_option = "SSE_KMS"
        kms_key_arn       = var.kms_key_arn
      }
    }
  }
}

locals {
  # Federated reference to a silver S3 Tables table from Athena. The catalog is
  # nested: "<s3tables_catalog>/<table_bucket>"."<namespace>"."<table>".
  silver_ref = "\"${var.s3tables_catalog}/${var.silver_table_bucket_name}\".\"silver\".\"events\""
  gold_ref   = "\"${var.s3tables_catalog}/${var.silver_table_bucket_name}\".\"gold\".\"events_daily\""
}

# Saved query: create a gold presentation view over the silver Iceberg table.
resource "aws_athena_named_query" "gold_view" {
  name        = "${var.name_prefix}-create-gold-events-daily-view"
  description = "Create/replace the gold daily-events view over silver S3 Tables"
  database    = var.gold_views_database
  workgroup   = aws_athena_workgroup.this.name

  query = <<-SQL
    CREATE OR REPLACE VIEW events_daily_v AS
    SELECT
      date_trunc('day', ingested_at) AS event_date,
      count(*)                       AS event_count
    FROM ${local.silver_ref}
    GROUP BY 1;
  SQL
}

# Saved query: smoke-test read against the gold Iceberg table.
resource "aws_athena_named_query" "gold_smoke_test" {
  name        = "${var.name_prefix}-gold-events-daily-count"
  description = "Row count of the gold events_daily table"
  database    = var.gold_views_database
  workgroup   = aws_athena_workgroup.this.name

  query = "SELECT count(*) AS rows FROM ${local.gold_ref};"
}
