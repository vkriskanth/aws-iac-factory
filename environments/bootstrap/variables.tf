variable "aws_region" {
  description = "AWS region for the data platform"
  type        = string
  default     = "us-east-2"
}

variable "deployer_role_name" {
  description = "Name of the IAM role that Terraform assumes to build the data platform"
  type        = string
  default     = "data-platform-deployer"
}

variable "trusted_principal_arns" {
  description = "IAM principal ARNs (admin user/SSO permission-set role, GitHub OIDC role, etc.) allowed to assume the deployer role"
  type        = list(string)

  validation {
    condition     = length(var.trusted_principal_arns) > 0
    error_message = "Provide at least one trusted principal ARN that may assume the deployer role."
  }
}

variable "max_session_duration" {
  description = "Maximum assumed-role session duration in seconds"
  type        = number
  default     = 3600
}
