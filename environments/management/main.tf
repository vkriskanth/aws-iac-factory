terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Configure backend in backend.tf
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "management"
      ManagedBy   = "Terraform"
      Factory     = "aws-iac-factory"
    }
  }
}
