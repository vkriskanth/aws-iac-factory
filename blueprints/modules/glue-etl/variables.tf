variable "name_prefix" {
  description = "Prefix for Glue resources (jobs, role)"
  type        = string
}

variable "glue_version" {
  description = "AWS Glue version. 6.0 (Apache Spark 4.1 / Python 3.13 / Java 17) with Apache Iceberg v3 + S3 Tables support."
  type        = string
  default     = "6.0"
}

variable "scripts_bucket" {
  description = "Bucket (glue-assets) that holds job scripts, temp, and spark logs"
  type        = string
}

variable "bronze_bucket" {
  description = "Bronze general-purpose bucket name"
  type        = string
}

variable "silver_table_bucket_arn" {
  description = "ARN of the silver S3 Tables table bucket"
  type        = string
}

variable "silver_namespace" {
  description = "S3 Tables namespace for silver"
  type        = string
  default     = "silver"
}

variable "gold_namespace" {
  description = "S3 Tables namespace for gold"
  type        = string
  default     = "gold"
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for S3/CloudWatch/bookmark encryption"
  type        = string
}

variable "connections" {
  description = "Glue connection names attached to jobs (e.g. Aurora JDBC, added in Round 6)"
  type        = list(string)
  default     = []
}

variable "worker_type" {
  description = "Glue worker type"
  type        = string
  default     = "G.1X"
}

variable "number_of_workers" {
  description = "Number of Glue workers per job"
  type        = number
  default     = 2
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
