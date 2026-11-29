# ---------------------------------------------------------------------------
# Data platform baseline — composes the medallion lakehouse + RAG vector store.
# Built incrementally round-by-round; each module is independently applyable.
# ---------------------------------------------------------------------------

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

locals {
  ssm_base   = "${var.ssm_prefix}/${var.environment}"
  account_id = data.aws_caller_identity.current.account_id

  common_tags = merge(var.tags, {
    Platform    = "data-platform"
    Environment = var.environment
  })

  # Globally unique general-purpose bucket names (account-scoped suffix).
  bucket_names = {
    bronze         = "${var.name_prefix}-bronze-${local.account_id}"
    athena_results = "${var.name_prefix}-athena-results-${local.account_id}"
    glue_assets    = "${var.name_prefix}-glue-assets-${local.account_id}"
    logs           = "${var.name_prefix}-logs-${local.account_id}"
  }

  silver_table_bucket_name = "${var.name_prefix}-silver"
}

# --- Round 1: networking + encryption ----------------------------------------
module "vpc" {
  source = "../../modules/vpc"

  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway
  tags               = local.common_tags
}

module "kms" {
  source = "../../modules/kms"

  name_prefix = var.name_prefix
  tags        = local.common_tags
}
