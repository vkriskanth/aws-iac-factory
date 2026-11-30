variable "bronze_bucket_arn" {
  description = "ARN of the bronze S3 bucket to register with Lake Formation"
  type        = string
}

variable "grant_databases" {
  description = "Glue database names on which to grant producer principals DB-level permissions"
  type        = list(string)
  default     = []
}

variable "data_access_principals" {
  description = "Producer IAM principal ARNs (e.g. the Glue job role) granted DB-level + data-location access on bronze"
  type        = list(string)
  default     = []
}

variable "hybrid_access_enabled" {
  description = "Allow both IAM and Lake Formation permissions on the registered location (eases migration/crawlers)"
  type        = bool
  default     = true
}

# --- Query side (analysts) ----------------------------------------------------
variable "query_principals" {
  description = "Analyst/query IAM principal ARNs granted read access on bronze, gold-views, and the federated silver/gold catalog"
  type        = list(string)
  default     = []
}

variable "bronze_database" {
  description = "Glue database name for the bronze layer (query principals get DESCRIBE)"
  type        = string
  default     = null
}

variable "gold_views_database" {
  description = "Glue database name for the gold-views layer (query principals get DESCRIBE/CREATE_TABLE/DROP to manage Athena views)"
  type        = string
  default     = null
}

# --- S3 Tables federated catalog ----------------------------------------------
variable "enable_s3tables_federation" {
  description = "Register the S3 Tables federated catalog with Lake Formation and grant query principals on silver/gold"
  type        = bool
  default     = true
}

variable "s3tables_resource_arn" {
  description = "S3 Tables resource ARN to register with Lake Formation (account+region wildcard, e.g. arn:aws:s3tables:<region>:<account>:bucket/*)"
  type        = string
  default     = null
}

variable "s3tables_catalog_name" {
  description = "Name of the federated Glue catalog for S3 Tables (created once in bootstrap)"
  type        = string
  default     = "s3tablescatalog"
}

variable "silver_table_bucket_name" {
  description = "Name of the silver S3 Tables table bucket (used to build the federated catalog_id)"
  type        = string
  default     = null
}

variable "silver_namespaces" {
  description = "S3 Tables namespaces (federated databases) that query principals may read"
  type        = list(string)
  default     = ["silver", "gold"]
}

variable "account_id" {
  description = "AWS account ID, used to build the federated catalog_id"
  type        = string
  default     = null
}

variable "s3tables_federation_role_name" {
  description = "Name of the IAM role Lake Formation assumes for S3 Tables federation (created under /data-platform/)"
  type        = string
  default     = "lakeformation-s3tables-federation"
}
