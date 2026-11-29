variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "us-east-2"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "nonprod"
}

variable "name_prefix" {
  description = "Prefix applied to resource names"
  type        = string
  default     = "dp-nonprod"
}

variable "deployer_role_arn" {
  description = "ARN of the data-platform-deployer role (from the bootstrap stack output)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the platform VPC"
  type        = string
  default     = "10.40.0.0/16"
}

variable "az_count" {
  description = "Number of AZs to span"
  type        = number
  default     = 2
}

variable "enable_nat_gateway" {
  description = "Create a NAT gateway for private subnet egress"
  type        = bool
  default     = true
}

variable "aurora_database_name" {
  description = "Initial database name for the Aurora vector store"
  type        = string
  default     = "ragvectors"
}

variable "aurora_engine_version" {
  description = "Aurora PostgreSQL engine version. null lets AWS pick the current default; pin to a value confirmed available in-region via 'aws rds describe-db-engine-versions --engine aurora-postgresql --region us-east-2'"
  type        = string
  default     = null
}

variable "aurora_min_acu" {
  description = "Aurora Serverless v2 minimum ACU"
  type        = number
  default     = 0.5
}

variable "aurora_max_acu" {
  description = "Aurora Serverless v2 maximum ACU"
  type        = number
  default     = 4
}
