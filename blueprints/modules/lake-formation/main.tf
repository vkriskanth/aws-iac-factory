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
  # Federated S3 Tables catalog_id is nested: "<account>:<catalog>/<table_bucket>".
  # Namespaces (silver, gold) appear as databases underneath it.
  federated_catalog_id = (
    var.enable_s3tables_federation && var.account_id != null && var.silver_table_bucket_name != null
    ? "${var.account_id}:${var.s3tables_catalog_name}/${var.silver_table_bucket_name}"
    : null
  )
}

# ---------------------------------------------------------------------------
# Bronze (general-purpose S3) — register the location + producer grants.
# ---------------------------------------------------------------------------

# Register the bronze S3 location with Lake Formation using the LF
# service-linked role. Hybrid access lets Glue crawlers/jobs that still rely on
# IAM continue to work alongside LF grants.
resource "aws_lakeformation_resource" "bronze" {
  arn                     = var.bronze_bucket_arn
  use_service_linked_role = true
  hybrid_access_enabled   = var.hybrid_access_enabled
}

# Database-level grants for producer principals (e.g. the Glue job role).
# for_each is keyed by the principal's list index (static) rather than its ARN,
# which is computed (known only after the Glue role is created).
resource "aws_lakeformation_permissions" "database" {
  for_each = {
    for pair in setproduct(range(length(var.data_access_principals)), var.grant_databases) :
    "${pair[0]}|${pair[1]}" => { principal = var.data_access_principals[pair[0]], database = pair[1] }
  }

  principal   = each.value.principal
  permissions = ["DESCRIBE", "CREATE_TABLE", "ALTER", "DROP"]

  database {
    name = each.value.database
  }
}

# Data-location access on the bronze bucket for the same producer principals.
resource "aws_lakeformation_permissions" "bronze_location" {
  for_each = { for i, p in var.data_access_principals : tostring(i) => p }

  principal   = each.value
  permissions = ["DATA_LOCATION_ACCESS"]

  data_location {
    arn = var.bronze_bucket_arn
  }

  depends_on = [aws_lakeformation_resource.bronze]
}

# ---------------------------------------------------------------------------
# Query side (analysts) — read grants on the Glue catalog databases.
# ---------------------------------------------------------------------------

# Bronze Glue DB — query principals get DESCRIBE.
resource "aws_lakeformation_permissions" "query_bronze_db" {
  for_each = var.bronze_database == null ? {} : { for i, p in var.query_principals : tostring(i) => p }

  principal   = each.value
  permissions = ["DESCRIBE"]

  database {
    name = var.bronze_database
  }
}

# Gold-views Glue DB — query principals create/replace Athena views here.
resource "aws_lakeformation_permissions" "query_gold_views_db" {
  for_each = var.gold_views_database == null ? {} : { for i, p in var.query_principals : tostring(i) => p }

  principal   = each.value
  permissions = ["DESCRIBE", "CREATE_TABLE", "DROP"]

  database {
    name = var.gold_views_database
  }
}

# ---------------------------------------------------------------------------
# S3 Tables federated catalog — register with LF + grant the query side.
# The catalog itself is created once in bootstrap (no Terraform resource for a
# federated Glue catalog); here we register it with Lake Formation.
# ---------------------------------------------------------------------------

# S3 Tables federation cannot use the LF service-linked role (RegisterResource
# fails with "Unsupported resource path"); it needs a customer-managed role that
# Lake Formation assumes to read the table buckets and update the Glue catalog.
data "aws_partition" "current" {}

data "aws_iam_policy_document" "s3tables_trust" {
  statement {
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["lakeformation.amazonaws.com"]
    }
  }
}

data "aws_iam_policy_document" "s3tables_access" {
  statement {
    sid       = "LakeFormationPermissions"
    actions   = ["lakeformation:GetDataAccess"]
    resources = ["*"]
  }
  statement {
    sid       = "GlueCatalog"
    actions   = ["glue:GetCatalog", "glue:GetDatabase", "glue:GetDatabases", "glue:GetTable", "glue:GetTables", "glue:CreateTable", "glue:UpdateTable", "glue:CreateDatabase", "glue:UpdateDatabase"]
    resources = ["*"]
  }
  statement {
    sid       = "S3Tables"
    actions   = ["s3tables:*"]
    resources = ["*"]
  }
  statement {
    sid       = "Logs"
    actions   = ["logs:CreateLogGroup", "logs:CreateLogStream", "logs:PutLogEvents"]
    resources = ["arn:${data.aws_partition.current.partition}:logs:*:*:*"]
  }
}

resource "aws_iam_role" "s3tables_federation" {
  count = var.enable_s3tables_federation && var.s3tables_resource_arn != null ? 1 : 0

  name               = var.s3tables_federation_role_name
  path               = "/data-platform/"
  assume_role_policy = data.aws_iam_policy_document.s3tables_trust.json
}

resource "aws_iam_role_policy" "s3tables_federation" {
  count = length(aws_iam_role.s3tables_federation)

  name   = "s3tables-federation"
  role   = aws_iam_role.s3tables_federation[0].id
  policy = data.aws_iam_policy_document.s3tables_access.json
}

resource "aws_lakeformation_resource" "s3tables" {
  count = var.enable_s3tables_federation && var.s3tables_resource_arn != null ? 1 : 0

  arn             = var.s3tables_resource_arn
  role_arn        = aws_iam_role.s3tables_federation[0].arn
  with_federation = true

  depends_on = [aws_iam_role_policy.s3tables_federation]
}

locals {
  # query_principals x silver_namespaces, only when federation is wired.
  # Keyed by principal index (static) + namespace to keep plan-time-known keys.
  federated_grants = (
    local.federated_catalog_id == null ? {} : {
      for pair in setproduct(range(length(var.query_principals)), var.silver_namespaces) :
      "${pair[0]}|${pair[1]}" => { principal = var.query_principals[pair[0]], namespace = pair[1] }
    }
  )
}

# Federated silver/gold databases (namespaces) — DESCRIBE.
resource "aws_lakeformation_permissions" "query_federated_db" {
  for_each = local.federated_grants

  principal   = each.value.principal
  permissions = ["DESCRIBE"]

  database {
    catalog_id = local.federated_catalog_id
    name       = each.value.namespace
  }

  depends_on = [aws_lakeformation_resource.s3tables]
}

# Federated silver/gold tables (wildcard) — SELECT/DESCRIBE.
resource "aws_lakeformation_permissions" "query_federated_tables" {
  for_each = local.federated_grants

  principal   = each.value.principal
  permissions = ["SELECT", "DESCRIBE"]

  table {
    catalog_id    = local.federated_catalog_id
    database_name = each.value.namespace
    wildcard      = true
  }

  depends_on = [aws_lakeformation_resource.s3tables]
}
