# Remote state for the data-platform-nonprod environment.
# Partial config (backend "s3" {} in main.tf). Initialize with:
#   terraform init -backend-config=backend.hcl
# Uses S3-native locking (use_lockfile = true); no DynamoDB table required.
