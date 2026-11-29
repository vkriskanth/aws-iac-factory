terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  # Glue database names allow [a-z0-9_] only.
  prefix = replace(lower(var.db_prefix), "-", "_")
}

# Bronze: raw/landed data cataloged over a general-purpose S3 bucket.
resource "aws_glue_catalog_database" "bronze" {
  name         = "${local.prefix}_bronze"
  description  = "Bronze (raw) layer — general-purpose S3"
  location_uri = var.bronze_location_uri

  tags = merge(var.tags, { Layer = "bronze" })
}

# Gold views: holds Athena/Glue views over silver/gold (Round 5).
resource "aws_glue_catalog_database" "gold_views" {
  name        = "${local.prefix}_gold_views"
  description = "Gold presentation layer — Athena views over silver/gold"

  tags = merge(var.tags, { Layer = "gold" })
}
