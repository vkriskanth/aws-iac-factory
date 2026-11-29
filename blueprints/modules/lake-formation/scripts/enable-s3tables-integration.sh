#!/usr/bin/env bash
# One-time: enable S3 Tables <-> analytics (Glue/Athena/Lake Formation) integration.
#
# The AWS Terraform provider (v5.x) has no `aws_glue_catalog` resource for the
# federated catalog, so this account+region-level step is done via the CLI.
# Creates the `s3tablescatalog` federated Glue catalog and registers it with
# Lake Formation. Idempotent-ish: re-running after it exists returns an error
# you can ignore.
#
# Run as a principal with glue:CreateCatalog + lakeformation:RegisterResource
# (the data-platform-deployer role, or an admin). Requires AWS CLI v2.
#
# Usage: AWS_REGION=us-east-2 ./enable-s3tables-integration.sh
set -euo pipefail

REGION="${AWS_REGION:-us-east-2}"
ACCOUNT_ID="$(aws sts get-caller-identity --query Account --output text)"
S3TABLES_ARN="arn:aws:s3tables:${REGION}:${ACCOUNT_ID}:bucket/*"

echo ">> Creating federated Glue catalog 's3tablescatalog' in ${REGION} (account ${ACCOUNT_ID})"
aws glue create-catalog \
  --region "${REGION}" \
  --name s3tablescatalog \
  --catalog-input "{
    \"FederatedCatalog\": {
      \"Identifier\": \"${S3TABLES_ARN}\",
      \"ConnectionName\": \"aws:s3tables\"
    },
    \"CreateDatabaseDefaultPermissions\": [],
    \"CreateTableDefaultPermissions\": []
  }" || echo "   (catalog may already exist — continuing)"

echo ">> Registering the S3 Tables catalog with Lake Formation (federated)"
aws lakeformation register-resource \
  --region "${REGION}" \
  --resource-arn "${S3TABLES_ARN}" \
  --with-federation \
  --use-service-linked-role || echo "   (resource may already be registered — continuing)"

echo ">> Done. Verify with:"
echo "   aws glue get-catalog --region ${REGION} --catalog-id ${ACCOUNT_ID}:s3tablescatalog"
