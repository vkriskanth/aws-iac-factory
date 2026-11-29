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

variable "github_repository" {
  description = "GitHub repository (owner/name) whose Actions workflows may assume the CI role"
  type        = string
  default     = "vkriskanth/aws-iac-factory"
}

variable "github_repository_immutable" {
  description = "Immutable repository identifier (owner@<owner_id>/name@<repo_id>) used in the OIDC sub claim when immutable subjects are enabled. Find it with: gh api repos/<owner>/<repo>/actions/oidc/customization/sub (sub_claim_prefix, minus 'repo:'). Empty to disable."
  type        = string
  default     = "vkriskanth@11816002/aws-iac-factory@1476175043"
}

variable "github_subjects" {
  description = "OIDC subject patterns (after 'repo:<repo>:') allowed to assume the CI role"
  type        = list(string)
  default     = ["pull_request", "ref:refs/heads/main"]
}

variable "github_actions_role_name" {
  description = "Name of the IAM role assumed by GitHub Actions"
  type        = string
  default     = "github-actions-ci"
}

variable "create_github_oidc_provider" {
  description = "Create the GitHub OIDC provider. Set false if the account already has one (only one per URL is allowed)"
  type        = bool
  default     = true
}
