# ---------------------------------------------------------------------------
# GitHub Actions OIDC: lets CI assume a role with no long-lived keys.
# Set the `github_actions_role_arn` output as the AWS_ROLE_ARN repo variable.
# ---------------------------------------------------------------------------

resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_oidc_provider ? 1 : 0

  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
  # AWS validates GitHub's certificate chain itself; the value is required by
  # older provider versions but otherwise ignored.
  thumbprint_list = ["6938fd4d98bab03faadb97b34396831e3780aea1"]
}

data "aws_iam_openid_connect_provider" "github" {
  count = var.create_github_oidc_provider ? 0 : 1

  url = "https://token.actions.githubusercontent.com"
}

locals {
  github_oidc_provider_arn = var.create_github_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn : data.aws_iam_openid_connect_provider.github[0].arn
}

data "aws_iam_policy_document" "github_actions_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [local.github_oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      # Accept both the classic "repo:owner/name:..." subject and GitHub's
      # immutable form "repo:owner@<id>/name@<id>:..." (used when the repo's
      # OIDC customization has use_immutable_subject = true).
      values = flatten([
        for prefix in compact([var.github_repository, var.github_repository_immutable]) : [
          for s in var.github_subjects : "repo:${prefix}:${s}"
        ]
      ])
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name                 = var.github_actions_role_name
  description          = "Assumed by GitHub Actions in ${var.github_repository} via OIDC (read-only)"
  assume_role_policy   = data.aws_iam_policy_document.github_actions_trust.json
  max_session_duration = var.max_session_duration
}

# Read-only: enough for plan/validate/test jobs. Grant more (or let this role
# assume the deployer role) only when a workflow needs to change infrastructure.
resource "aws_iam_role_policy_attachment" "github_actions_readonly" {
  role       = aws_iam_role.github_actions.name
  policy_arn = "arn:${local.partition}:iam::aws:policy/ReadOnlyAccess"
}
