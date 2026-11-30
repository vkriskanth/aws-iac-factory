terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Partial backend config. Supply the bucket/key/region via a backend file:
  #   terraform init -backend-config=backend.hcl
  # See backend.hcl.example and backend.tf.
  backend "s3" {}
}

# The bootstrap stack is run by an ADMIN/SSO credential (not the deployer role),
# because it is the stack that creates the deployer role.
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "bootstrap"
      ManagedBy   = "Terraform"
      Factory     = "aws-iac-factory"
      Platform    = "data-platform"
    }
  }
}

data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
}
