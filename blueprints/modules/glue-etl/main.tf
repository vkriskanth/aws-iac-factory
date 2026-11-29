terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

resource "aws_glue_security_configuration" "this" {
  name = "${var.name_prefix}-sec"

  encryption_configuration {
    cloudwatch_encryption {
      cloudwatch_encryption_mode = "SSE-KMS"
      kms_key_arn                = var.kms_key_arn
    }
    job_bookmarks_encryption {
      job_bookmarks_encryption_mode = "CSE-KMS"
      kms_key_arn                   = var.kms_key_arn
    }
    s3_encryption {
      s3_encryption_mode = "SSE-KMS"
      kms_key_arn        = var.kms_key_arn
    }
  }
}

# Upload the PySpark scripts to the glue-assets bucket.
resource "aws_s3_object" "scripts" {
  for_each = toset(["bronze_to_silver", "silver_to_gold"])

  bucket      = var.scripts_bucket
  key         = "scripts/${each.value}.py"
  source      = "${path.module}/scripts/${each.value}.py"
  source_hash = filemd5("${path.module}/scripts/${each.value}.py")
}

locals {
  script_base = "s3://${var.scripts_bucket}/scripts"

  # Spark/Iceberg config common to both jobs. Glue 6.0 ships the S3 Tables
  # Iceberg catalog; `--datalake-formats iceberg` enables the runtime.
  common_arguments = {
    "--datalake-formats"                 = "iceberg"
    "--enable-metrics"                   = "true"
    "--enable-continuous-cloudwatch-log" = "true"
    "--enable-spark-ui"                  = "true"
    "--spark-event-logs-path"            = "s3://${var.scripts_bucket}/spark-logs/"
    "--TempDir"                          = "s3://${var.scripts_bucket}/tmp/"
    "--job-bookmark-option"              = "job-bookmark-enable"
    "--TABLE_BUCKET_ARN"                 = var.silver_table_bucket_arn
    "--enable-job-insights"              = "true"
  }
}

resource "aws_glue_job" "bronze_to_silver" {
  name                   = "${var.name_prefix}-bronze-to-silver"
  role_arn               = aws_iam_role.glue.arn
  glue_version           = var.glue_version
  worker_type            = var.worker_type
  number_of_workers      = var.number_of_workers
  security_configuration = aws_glue_security_configuration.this.name
  connections            = var.connections
  tags                   = var.tags

  command {
    name            = "glueetl"
    script_location = "${local.script_base}/bronze_to_silver.py"
    python_version  = "3"
  }

  default_arguments = merge(local.common_arguments, {
    "--BRONZE_PATH"      = "s3://${var.bronze_bucket}/"
    "--TARGET_NAMESPACE" = var.silver_namespace
  })

  execution_property {
    max_concurrent_runs = 1
  }

  depends_on = [aws_s3_object.scripts]
}

resource "aws_glue_job" "silver_to_gold" {
  name                   = "${var.name_prefix}-silver-to-gold"
  role_arn               = aws_iam_role.glue.arn
  glue_version           = var.glue_version
  worker_type            = var.worker_type
  number_of_workers      = var.number_of_workers
  security_configuration = aws_glue_security_configuration.this.name
  connections            = var.connections
  tags                   = var.tags

  command {
    name            = "glueetl"
    script_location = "${local.script_base}/silver_to_gold.py"
    python_version  = "3"
  }

  default_arguments = merge(local.common_arguments, {
    "--SOURCE_NAMESPACE" = var.silver_namespace
    "--TARGET_NAMESPACE" = var.gold_namespace
  })

  execution_property {
    max_concurrent_runs = 1
  }

  depends_on = [aws_s3_object.scripts]
}
