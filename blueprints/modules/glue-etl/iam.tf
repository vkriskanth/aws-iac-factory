data "aws_partition" "current" {}

locals {
  partition = data.aws_partition.current.partition
}

data "aws_iam_policy_document" "glue_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["glue.amazonaws.com"]
    }
  }
}

# Platform roles live under the /data-platform/ path so the deployer policy can
# scope IAM management to them regardless of the environment name prefix.
resource "aws_iam_role" "glue" {
  name               = "${var.name_prefix}-glue"
  path               = "/data-platform/"
  assume_role_policy = data.aws_iam_policy_document.glue_assume.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "glue_service" {
  role       = aws_iam_role.glue.name
  policy_arn = "arn:${local.partition}:iam::aws:policy/service-role/AWSGlueServiceRole"
}

data "aws_iam_policy_document" "glue_permissions" {
  statement {
    sid    = "DataLakeS3"
    effect = "Allow"
    actions = [
      "s3:GetObject",
      "s3:PutObject",
      "s3:DeleteObject",
      "s3:ListBucket",
      "s3:GetBucketLocation",
    ]
    resources = [
      "arn:${local.partition}:s3:::${var.scripts_bucket}",
      "arn:${local.partition}:s3:::${var.scripts_bucket}/*",
      "arn:${local.partition}:s3:::${var.bronze_bucket}",
      "arn:${local.partition}:s3:::${var.bronze_bucket}/*",
    ]
  }

  statement {
    sid    = "S3TablesAccess"
    effect = "Allow"
    actions = [
      "s3tables:GetTableBucket",
      "s3tables:ListTableBuckets",
      "s3tables:GetNamespace",
      "s3tables:ListNamespaces",
      "s3tables:CreateNamespace",
      "s3tables:GetTable",
      "s3tables:ListTables",
      "s3tables:CreateTable",
      "s3tables:UpdateTableMetadataLocation",
      "s3tables:GetTableMetadataLocation",
      "s3tables:GetTableData",
      "s3tables:PutTableData",
    ]
    resources = [
      var.silver_table_bucket_arn,
      "${var.silver_table_bucket_arn}/*",
    ]
  }

  statement {
    sid    = "LakeFormationDataAccess"
    effect = "Allow"
    actions = [
      "lakeformation:GetDataAccess",
      "glue:GetDatabase",
      "glue:GetDatabases",
      "glue:GetTable",
      "glue:GetTables",
      "glue:CreateTable",
      "glue:UpdateTable",
      "glue:GetPartition",
      "glue:GetPartitions",
      "glue:BatchCreatePartition",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "Observability"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents",
      "cloudwatch:PutMetricData",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "KmsUse"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:Encrypt",
      "kms:GenerateDataKey",
      "kms:DescribeKey",
    ]
    resources = [var.kms_key_arn]
  }
}

resource "aws_iam_policy" "glue" {
  name   = "${var.name_prefix}-glue"
  path   = "/data-platform/"
  policy = data.aws_iam_policy_document.glue_permissions.json
}

resource "aws_iam_role_policy_attachment" "glue" {
  role       = aws_iam_role.glue.name
  policy_arn = aws_iam_policy.glue.arn
}
