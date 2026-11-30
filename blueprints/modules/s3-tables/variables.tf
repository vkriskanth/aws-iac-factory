variable "table_bucket_name" {
  description = "Name of the S3 Tables table bucket (lowercase, 3-63 chars)"
  type        = string
}

variable "namespaces" {
  description = "Namespaces (logical schemas) to create in the table bucket, e.g. [\"silver\", \"gold\"]"
  type        = list(string)
  default     = ["silver", "gold"]
}

variable "kms_key_arn" {
  description = "Optional KMS CMK ARN for table bucket encryption. If null, uses S3-managed keys."
  type        = string
  default     = null
}

variable "unreferenced_file_removal_days" {
  description = "Days before unreferenced Iceberg data files are eligible for removal (maintenance)"
  type        = number
  default     = 7
}
