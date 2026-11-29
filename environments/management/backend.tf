# Configure S3 backend for remote state
# Example:
# terraform {
#   backend "s3" {
#     bucket         = "my-tf-state"
#     key            = "aws-iac-factory/management/terraform.tfstate"
#     region         = "us-east-1"
#     encrypt        = true
#     dynamodb_table = "terraform-locks"
#   }
# }
