# Remote state for the bootstrap stack.
#
# The backend is configured partially (see the empty `backend "s3" {}` block in
# main.tf) so that the bucket is not hard-coded. Supply the values at init time:
#
#   terraform init -backend-config=backend.hcl
#
# Uses S3-native state locking (use_lockfile = true, Terraform >= 1.11) — no
# DynamoDB lock table required. The state bucket is created manually by the
# operator (versioning + encryption + public-access-block enabled).
