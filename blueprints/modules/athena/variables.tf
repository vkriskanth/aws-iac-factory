variable "name_prefix" {
  description = "Prefix for the Athena workgroup name"
  type        = string
}

variable "results_bucket" {
  description = "Bucket for Athena query results"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS CMK ARN for encrypting query results"
  type        = string
}

variable "gold_views_database" {
  description = "Glue database holding gold presentation views"
  type        = string
}

variable "s3tables_catalog" {
  description = "Federated Glue catalog name for S3 Tables"
  type        = string
  default     = "s3tablescatalog"
}

variable "silver_table_bucket_name" {
  description = "S3 Tables bucket name (used to build the federated reference in example views)"
  type        = string
}

variable "bytes_scanned_cutoff" {
  description = "Per-query data scan limit in bytes (cost guard). 0 disables."
  type        = number
  default     = 0
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
