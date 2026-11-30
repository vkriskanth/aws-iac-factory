variable "db_prefix" {
  description = "Prefix for Glue database names (hyphens are converted to underscores)"
  type        = string
}

variable "bronze_location_uri" {
  description = "s3:// URI backing the bronze database"
  type        = string
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
