variable "environment" {
  description = "Environment name (e.g. nonprod, prod)"
  type        = string
}

variable "name_prefix" {
  description = "Prefix applied to resource names (e.g. dp-nonprod)"
  type        = string
}

variable "ssm_prefix" {
  description = "Base path for published SSM parameters"
  type        = string
  default     = "/data-platform"
}

# --- Networking ---------------------------------------------------------------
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

# --- Aurora (published to SSM in Round 1; provisioned in Round 6) -------------
variable "aurora_database_name" {
  description = "Initial database name for the Aurora PostgreSQL vector store"
  type        = string
  default     = "ragvectors"
}

variable "aurora_min_acu" {
  description = "Aurora Serverless v2 minimum capacity units"
  type        = number
  default     = 0.5
}

variable "aurora_max_acu" {
  description = "Aurora Serverless v2 maximum capacity units"
  type        = number
  default     = 4
}

variable "lake_formation_principals" {
  description = "Extra IAM principal ARNs granted Lake Formation data access (analyst roles, etc.). The Glue job role is added automatically in Round 4."
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags applied to all resources"
  type        = map(string)
  default     = {}
}
