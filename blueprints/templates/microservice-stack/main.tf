terraform {
  required_version = ">= 1.9.0"
}

# Microservice Stack Blueprint
# Composes VPC, EKS, and RDS modules into a complete microservice baseline

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

# Reference VPC module
module "vpc" {
  source = "../../modules/vpc"

  vpc_cidr            = var.vpc_cidr
  enable_nat_gateway  = true
}

output "vpc_id" {
  value = module.vpc.vpc_id
}
