terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Partial backend — supply values via: terraform init -backend-config=backend.hcl
  backend "s3" {}
}

provider "aws" {
  region = var.aws_region

  # Assume the deployer role created by environments/bootstrap.
  assume_role {
    role_arn = var.deployer_role_arn
  }

  default_tags {
    tags = {
      Environment = var.environment
      ManagedBy   = "Terraform"
      Factory     = "aws-iac-factory"
      Platform    = "data-platform"
    }
  }
}

module "platform" {
  source = "../../blueprints/templates/data-platform-baseline"

  environment        = var.environment
  name_prefix        = var.name_prefix
  vpc_cidr           = var.vpc_cidr
  az_count           = var.az_count
  enable_nat_gateway = var.enable_nat_gateway

  aurora_database_name  = var.aurora_database_name
  aurora_engine_version = var.aurora_engine_version
  aurora_min_acu        = var.aurora_min_acu
  aurora_max_acu        = var.aurora_max_acu
}
