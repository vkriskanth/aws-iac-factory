# Designate the deployer role (and the bootstrapping admin) as Lake Formation
# data lake administrators so later stacks can register locations and manage
# LF permissions. Keeping IAM-allowed-principals default to the "Super" setting
# is NOT done here; all access is governed through Lake Formation grants.
resource "aws_lakeformation_data_lake_settings" "this" {
  admins = [
    aws_iam_role.deployer.arn,
    data.aws_caller_identity.current.arn,
  ]

  # Omitting create_database_default_permissions/create_table_default_permissions
  # (rather than declaring them as empty blocks) is what clears the default
  # IAM-allowed-principals grant; an empty block instead sends a
  # PrincipalPermissions entry with principal = "", which AWS rejects as an
  # invalid ARN. Omitting them here means all access must go through explicit
  # Lake Formation grants.
}
