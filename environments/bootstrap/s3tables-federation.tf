# ---------------------------------------------------------------------------
# S3 Tables <-> analytics federation: create the `s3tablescatalog` federated
# Glue catalog once per account+region.
#
# The AWS provider (v5.x) has NO resource for a federated Glue catalog, so this
# is the one imperative step in the build. It lives in bootstrap because the
# bootstrap stack runs with the admin credentials directly (it does not assume
# the deployer role), so `local-exec` inherits working credentials. Registering
# this catalog WITH Lake Formation + granting on it is done later in Terraform
# by the lake-formation module (run as the deployer, which bootstrap designates
# an LF admin). See environments/bootstrap/lakeformation.tf.
# ---------------------------------------------------------------------------

resource "terraform_data" "s3tables_catalog" {
  triggers_replace = {
    account_id = local.account_id
    region     = var.aws_region
    catalog    = "s3tablescatalog"
  }

  # Get-or-create: tolerate an already-existing catalog so re-runs don't error.
  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    environment = {
      AWS_REGION = var.aws_region
      CATALOG_INPUT = jsonencode({
        FederatedCatalog = {
          Identifier     = "arn:${local.partition}:s3tables:${var.aws_region}:${local.account_id}:bucket/*"
          ConnectionName = "aws:s3tables"
        }
        CreateDatabaseDefaultPermissions = []
        CreateTableDefaultPermissions    = []
      })
    }
    command = <<-EOT
      set -euo pipefail
      if aws glue get-catalog --catalog-id s3tablescatalog --region "$AWS_REGION" >/dev/null 2>&1; then
        echo ">> s3tablescatalog already exists in $AWS_REGION — skipping create"
      else
        echo ">> Creating federated Glue catalog 's3tablescatalog' in $AWS_REGION"
        aws glue create-catalog \
          --region "$AWS_REGION" \
          --name s3tablescatalog \
          --catalog-input "$CATALOG_INPUT"
      fi
    EOT
  }

  # Clean up on destroy so the account+region returns to a pristine state.
  provisioner "local-exec" {
    when        = destroy
    interpreter = ["/bin/bash", "-c"]
    environment = {
      AWS_REGION = self.triggers_replace.region
    }
    command = <<-EOT
      set -euo pipefail
      aws glue delete-catalog --catalog-id s3tablescatalog --region "$AWS_REGION" \
        || echo ">> s3tablescatalog not present — nothing to delete"
    EOT
  }
}
