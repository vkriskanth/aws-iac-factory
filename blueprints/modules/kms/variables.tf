variable "name_prefix" {
  description = "Prefix applied to KMS alias names"
  type        = string
}

variable "keys" {
  description = "Map of logical key name => description. One CMK + alias is created per entry."
  type        = map(string)
  default = {
    data    = "Encrypts data lake S3 buckets and S3 Tables"
    logs    = "Encrypts CloudWatch log groups"
    secrets = "Encrypts RDS storage and Secrets Manager secrets"
  }
}

variable "deletion_window_in_days" {
  description = "Waiting period before a scheduled key deletion completes"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
