output "deployer_role_arn" {
  description = "ARN of the deployer role; set this as assume_role.role_arn in other stacks"
  value       = aws_iam_role.deployer.arn
}

output "deployer_role_name" {
  description = "Name of the deployer role"
  value       = aws_iam_role.deployer.name
}

output "account_id" {
  description = "AWS account ID the platform is deployed into"
  value       = local.account_id
}

output "github_actions_role_arn" {
  description = "ARN for the AWS_ROLE_ARN GitHub repo variable"
  value       = aws_iam_role.github_actions.arn
}
