# Bootstrap — deployer role + remote state

One-time stack, run by an **admin / SSO** credential. It creates the
`data-platform-deployer` IAM role (assumed by all other stacks) and designates it
as a Lake Formation administrator.

## Prerequisites (manual)

1. Create the S3 state bucket in `us-east-2` with **versioning**, **encryption**,
   and **Block Public Access** enabled, e.g. `tf-state-<account_id>-us-east-2`.
2. Authenticate as an admin/SSO principal with permission to create IAM roles and
   set Lake Formation settings.

## Run

```bash
cd environments/bootstrap
cp backend.hcl.example backend.hcl                 # edit bucket name
cp terraform.tfvars.example terraform.tfvars       # edit trusted_principal_arns

terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

## After apply

`terraform output deployer_role_arn` gives the ARN used by every other stack via
the provider `assume_role` block. Verify:

```bash
aws lakeformation get-data-lake-settings --query 'DataLakeSettings.DataLakeAdmins'
```

> Notes
> - State locking is S3-native (`use_lockfile = true`); no DynamoDB table needed
>   (Terraform >= 1.11).
> - This stack is **not** assumed into the deployer role — it is what *creates* it.
