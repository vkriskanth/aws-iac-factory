terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_partition" "current" {}

locals {
  root_arn = "arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"

  # AWS service principals permitted to use each CMK via the key policy.
  service_principals = {
    data    = ["s3.amazonaws.com", "s3tables.amazonaws.com", "glue.amazonaws.com", "athena.amazonaws.com"]
    logs    = ["logs.${data.aws_region.current.name}.amazonaws.com"]
    secrets = ["rds.amazonaws.com", "secretsmanager.amazonaws.com"]
  }
}

resource "aws_kms_key" "this" {
  for_each = var.keys

  description             = each.value
  deletion_window_in_days = var.deletion_window_in_days
  enable_key_rotation     = true

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = concat(
      [
        {
          Sid       = "EnableAccountAdmin"
          Effect    = "Allow"
          Principal = { AWS = local.root_arn }
          Action    = "kms:*"
          Resource  = "*"
        }
      ],
      length(lookup(local.service_principals, each.key, [])) > 0 ? [
        {
          Sid       = "AllowServiceUse"
          Effect    = "Allow"
          Principal = { Service = local.service_principals[each.key] }
          Action = [
            "kms:Encrypt",
            "kms:Decrypt",
            "kms:ReEncrypt*",
            "kms:GenerateDataKey*",
            "kms:DescribeKey",
            "kms:CreateGrant",
          ]
          Resource = "*"
        }
      ] : []
    )
  })

  tags = merge(var.tags, { Name = "${var.name_prefix}-${each.key}" })
}

resource "aws_kms_alias" "this" {
  for_each = var.keys

  name          = "alias/${var.name_prefix}-${each.key}"
  target_key_id = aws_kms_key.this[each.key].key_id
}
