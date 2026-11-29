# Prerequisites — one-time setup

One-time steps to run **before** `terraform apply` for the data platform. These
create the Terraform state backend, the deployer IAM role, and enable the two
integrations that have no Terraform resource. Target account **977237815226**,
region **us-east-2**.

> Run everything below as an **admin / SSO** identity unless a step says otherwise.

---

## 0. Tooling

| Tool | Version |
|------|---------|
| Terraform | **>= 1.11** (needed for S3 `use_lockfile`; the devcontainer pins 1.11 via `.tool-versions`) |
| AWS CLI | v2 |
| Credentials | an admin/SSO principal able to create IAM roles + set Lake Formation settings |

```bash
terraform version   # must be >= 1.11
aws sts get-caller-identity
```

---

## 1. Create the Terraform state bucket (manual)

**Bucket name:** `tf-state-977237815226-us-east-2`
(convention: `tf-state-<account-id>-<region>`)

```bash
BUCKET=tf-state-977237815226-us-east-2
REGION=us-east-2

aws s3api create-bucket \
  --bucket "$BUCKET" \
  --region "$REGION" \
  --create-bucket-configuration LocationConstraint="$REGION"

aws s3api put-bucket-versioning \
  --bucket "$BUCKET" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "$BUCKET" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"aws:kms"},"BucketKeyEnabled":true}]}'

aws s3api put-public-access-block \
  --bucket "$BUCKET" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true
```

> No DynamoDB lock table is needed — state locking uses S3 conditional writes
> (`use_lockfile = true`).

---

## 2. Bootstrap — create the deployer role (run as admin)

```bash
cd environments/bootstrap
cp backend.hcl.example backend.hcl                 # confirm bucket name
cp terraform.tfvars.example terraform.tfvars       # set trusted_principal_arns

terraform init -backend-config=backend.hcl
terraform apply

terraform output -raw deployer_role_arn            # copy this ARN for step 3
```

This creates `data-platform-deployer` (assumed by all other stacks) and makes it
a Lake Formation administrator.

---

## 3. Point the environment at the deployer role

```bash
cd ../data-platform-nonprod
cp backend.hcl.example backend.hcl                 # confirm bucket name + key
cp terraform.tfvars.example terraform.tfvars       # paste deployer_role_arn here
```

You can now `terraform init -backend-config=backend.hcl && terraform apply`
(see `environments/data-platform-nonprod/README.md` for the per-round
verification commands).

---

## 4. One-time integrations (no Terraform resource exists)

Run these as the **deployer role** (or admin).

### 4a. S3 Tables ↔ analytics federation — *after Round 2 (S3 Tables bucket exists), before running Glue on silver*

```bash
AWS_REGION=us-east-2 \
  ../../blueprints/modules/lake-formation/scripts/enable-s3tables-integration.sh
```

Creates the federated Glue catalog `s3tablescatalog` and registers it with Lake
Formation so Glue/Athena can read silver/gold Iceberg tables.

### 4b. Enable pgvector on Aurora — *after Round 6*

Connect from inside the VPC using the master secret, then:

```sql
CREATE EXTENSION IF NOT EXISTS vector;
```

Full example (table + HNSW index) is in
`blueprints/modules/rds-aurora/README.md`.

---

## Summary checklist

- [ ] Terraform >= 1.11 + AWS CLI v2, authenticated as admin
- [ ] State bucket `tf-state-977237815226-us-east-2` created (versioning + encryption + BPA)
- [ ] `environments/bootstrap` applied → deployer role ARN captured
- [ ] `environments/data-platform-nonprod` `backend.hcl` + `terraform.tfvars` filled in
- [ ] `terraform apply` for the platform
- [ ] S3 Tables federation script run
- [ ] pgvector extension enabled on Aurora
