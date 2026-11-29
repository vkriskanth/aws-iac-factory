variable "bronze_bucket_arn" {
  description = "ARN of the bronze S3 bucket to register with Lake Formation"
  type        = string
}

variable "grant_databases" {
  description = "Glue database names on which to grant data-access principals"
  type        = list(string)
  default     = []
}

variable "data_access_principals" {
  description = "IAM role/user ARNs granted SELECT/DESCRIBE on grant_databases and data-location access"
  type        = list(string)
  default     = []
}

variable "lf_tag_key" {
  description = "Lake Formation governance tag key"
  type        = string
  default     = "layer"
}

variable "lf_tag_values" {
  description = "Allowed values for the governance LF-tag"
  type        = list(string)
  default     = ["bronze", "silver", "gold"]
}

variable "hybrid_access_enabled" {
  description = "Allow both IAM and Lake Formation permissions on the registered location (eases migration/crawlers)"
  type        = bool
  default     = true
}
