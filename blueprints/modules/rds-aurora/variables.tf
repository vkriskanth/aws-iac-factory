variable "name_prefix" {
  description = "Prefix for Aurora resource names"
  type        = string
}

variable "vpc_id" {
  description = "VPC the cluster is deployed into"
  type        = string
}

variable "db_subnet_group_name" {
  description = "DB subnet group (private subnets)"
  type        = string
}

variable "allowed_security_group_ids" {
  description = "Security groups allowed to connect to PostgreSQL (e.g. Glue/VPC endpoint SG)"
  type        = list(string)
  default     = []
}

variable "allowed_cidrs" {
  description = "Additional CIDRs allowed to connect on 5432 (keep tight; private only)"
  type        = list(string)
  default     = []
}

variable "database_name" {
  description = "Initial database name"
  type        = string
  default     = "ragvectors"
}

variable "master_username" {
  description = "Master username"
  type        = string
  default     = "dbadmin"
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version (>= 15 for pgvector). null = let AWS pick the current default for the engine. Pin to a version confirmed available in-region via: aws rds describe-db-engine-versions --engine aurora-postgresql --query 'DBEngineVersions[].EngineVersion'"
  type        = string
  default     = null
}

variable "min_acu" {
  description = "Serverless v2 minimum capacity units"
  type        = number
  default     = 0.5
}

variable "max_acu" {
  description = "Serverless v2 maximum capacity units"
  type        = number
  default     = 4
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for storage + master-secret encryption"
  type        = string
}

variable "backup_retention_days" {
  description = "Automated backup retention"
  type        = number
  default     = 7
}

variable "deletion_protection" {
  description = "Protect the cluster from deletion"
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip the final snapshot on destroy (true for ephemeral/nonprod)"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
