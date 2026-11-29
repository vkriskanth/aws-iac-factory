terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Register the bronze S3 location with Lake Formation using the LF
# service-linked role. Hybrid access lets Glue crawlers/jobs that still rely on
# IAM continue to work alongside LF grants.
resource "aws_lakeformation_resource" "bronze" {
  arn                     = var.bronze_bucket_arn
  use_service_linked_role = true
  hybrid_access_enabled   = var.hybrid_access_enabled
}

# Governance tag used for tag-based access control across the medallion layers.
resource "aws_lakeformation_lf_tag" "layer" {
  key    = var.lf_tag_key
  values = var.lf_tag_values
}

# Database-level grants for data-access principals (e.g. the Glue job role,
# analyst roles). Empty by default; populated as those principals are created.
resource "aws_lakeformation_permissions" "database" {
  for_each = {
    for pair in setproduct(var.data_access_principals, var.grant_databases) :
    "${pair[0]}|${pair[1]}" => { principal = pair[0], database = pair[1] }
  }

  principal   = each.value.principal
  permissions = ["DESCRIBE", "CREATE_TABLE", "ALTER", "DROP"]

  database {
    name = each.value.database
  }
}

# Data-location access on the bronze bucket for the same principals.
resource "aws_lakeformation_permissions" "bronze_location" {
  for_each = toset(var.data_access_principals)

  principal   = each.value
  permissions = ["DATA_LOCATION_ACCESS"]

  data_location {
    arn = var.bronze_bucket_arn
  }

  depends_on = [aws_lakeformation_resource.bronze]
}
