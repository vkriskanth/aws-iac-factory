variable "bucket_name" {
  description = "Globally unique bucket name"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS CMK ARN used for SSE-KMS default encryption"
  type        = string
}

variable "versioning_enabled" {
  description = "Enable object versioning"
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Allow Terraform to delete a non-empty bucket (use only for ephemeral/dev)"
  type        = bool
  default     = false
}

variable "expiration_days" {
  description = "Expire current objects after N days (0 disables the rule)"
  type        = number
  default     = 0
}

variable "noncurrent_version_expiration_days" {
  description = "Expire noncurrent object versions after N days"
  type        = number
  default     = 90
}

variable "abort_incomplete_multipart_days" {
  description = "Abort incomplete multipart uploads after N days"
  type        = number
  default     = 7
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
