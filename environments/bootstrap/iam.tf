# ---------------------------------------------------------------------------
# Deployer role: the principal Terraform assumes to build the data platform.
# All non-bootstrap stacks set provider.assume_role.role_arn to this role.
# ---------------------------------------------------------------------------

data "aws_iam_policy_document" "deployer_trust" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "AWS"
      identifiers = var.trusted_principal_arns
    }
  }
}

resource "aws_iam_role" "deployer" {
  name                 = var.deployer_role_name
  description          = "Terraform deployer for the medallion data platform"
  assume_role_policy   = data.aws_iam_policy_document.deployer_trust.json
  max_session_duration = var.max_session_duration
}

# Service permissions needed to build every round. Intentionally broad on the
# relevant services for the initial build; Round 7 tightens these to known ARNs.
data "aws_iam_policy_document" "deployer_permissions" {
  statement {
    sid    = "DataLakeStorage"
    effect = "Allow"
    actions = [
      "s3:*",
      "s3tables:*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "CatalogAndGovernance"
    effect = "Allow"
    actions = [
      "glue:*",
      "lakeformation:*",
      "athena:*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "VectorDatabase"
    effect = "Allow"
    actions = [
      "rds:*",
      "rds-db:connect",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "Networking"
    effect = "Allow"
    actions = [
      "ec2:*",
    ]
    resources = ["*"]
  }

  statement {
    sid    = "ConfigAndSecrets"
    effect = "Allow"
    actions = [
      "ssm:*",
      "secretsmanager:*",
      "kms:*",
      "logs:*",
      "cloudwatch:*",
    ]
    resources = ["*"]
  }

  # IAM: allow creating/managing the service roles the platform needs
  # (Glue job role, etc.) and passing them to AWS services.
  statement {
    sid    = "IamServiceRoleManagement"
    effect = "Allow"
    actions = [
      "iam:CreateRole",
      "iam:DeleteRole",
      "iam:GetRole",
      "iam:TagRole",
      "iam:UntagRole",
      "iam:UpdateRole",
      "iam:UpdateAssumeRolePolicy",
      "iam:AttachRolePolicy",
      "iam:DetachRolePolicy",
      "iam:PutRolePolicy",
      "iam:DeleteRolePolicy",
      "iam:GetRolePolicy",
      "iam:ListRolePolicies",
      "iam:ListAttachedRolePolicies",
      "iam:CreatePolicy",
      "iam:DeletePolicy",
      "iam:GetPolicy",
      "iam:GetPolicyVersion",
      "iam:CreatePolicyVersion",
      "iam:DeletePolicyVersion",
      "iam:ListPolicyVersions",
      "iam:TagPolicy",
      "iam:UntagPolicy",
      "iam:CreateServiceLinkedRole",
    ]
    resources = [
      "arn:${local.partition}:iam::${local.account_id}:role/data-platform/*",
      "arn:${local.partition}:iam::${local.account_id}:policy/data-platform/*",
      "arn:${local.partition}:iam::${local.account_id}:role/aws-service-role/*",
    ]
  }

  # Lake Formation RegisterResource looks up its service-linked role by name
  # (GetRole), so IAM evaluates the unpathed ARN, which the aws-service-role/*
  # pattern above does not match. Create it on first use if absent.
  statement {
    sid    = "LakeFormationServiceLinkedRole"
    effect = "Allow"
    actions = [
      "iam:GetRole",
      "iam:ListAttachedRolePolicies",
      "iam:ListRolePolicies",
      "iam:GetRolePolicy",
    ]
    resources = [
      "arn:${local.partition}:iam::${local.account_id}:role/AWSServiceRoleForLakeFormationDataAccess",
      "arn:${local.partition}:iam::${local.account_id}:role/aws-service-role/lakeformation.amazonaws.com/AWSServiceRoleForLakeFormationDataAccess",
    ]
  }

  statement {
    sid       = "LakeFormationCreateServiceLinkedRole"
    effect    = "Allow"
    actions   = ["iam:CreateServiceLinkedRole"]
    resources = ["arn:${local.partition}:iam::${local.account_id}:role/aws-service-role/lakeformation.amazonaws.com/AWSServiceRoleForLakeFormationDataAccess"]

    condition {
      test     = "StringEquals"
      variable = "iam:AWSServiceName"
      values   = ["lakeformation.amazonaws.com"]
    }
  }

  statement {
    sid       = "IamPassRole"
    effect    = "Allow"
    actions   = ["iam:PassRole"]
    resources = ["arn:${local.partition}:iam::${local.account_id}:role/data-platform/*"]

    condition {
      test     = "StringEquals"
      variable = "iam:PassedToService"
      values = [
        "glue.amazonaws.com",
        "lakeformation.amazonaws.com",
        "rds.amazonaws.com",
      ]
    }
  }
}

resource "aws_iam_policy" "deployer" {
  name        = "${var.deployer_role_name}-permissions"
  description = "Permissions for the data platform Terraform deployer"
  policy      = data.aws_iam_policy_document.deployer_permissions.json
}

resource "aws_iam_role_policy_attachment" "deployer" {
  role       = aws_iam_role.deployer.name
  policy_arn = aws_iam_policy.deployer.arn
}
