# data-platform-nonprod

Medallion lakehouse (bronze/silver/gold) + RAG vector store in **us-east-2**,
applied by the `data-platform-deployer` role. Composes
`blueprints/templates/data-platform-baseline`.

## Apply order

Terraform is one stack, but it layers cleanly. Requires Terraform >= 1.11.

```bash
# Prereq (once): create the state bucket + run bootstrap (see ../bootstrap/README.md)

cd environments/data-platform-nonprod
cp backend.hcl.example backend.hcl                 # edit bucket name
cp terraform.tfvars.example terraform.tfvars       # paste deployer_role_arn
terraform init -backend-config=backend.hcl
terraform apply
```

`terraform apply` builds every round together. The `-target` flag can stage it
round-by-round if preferred (e.g. `-target=module.platform.module.vpc`).

## One-time manual steps

1. **S3 Tables ↔ analytics federation** (before running Glue/Athena on silver):
   ```bash
   AWS_REGION=us-east-2 ../../blueprints/modules/lake-formation/scripts/enable-s3tables-integration.sh
   ```
2. **pgvector** on Aurora — see `../../blueprints/modules/rds-aurora/README.md`.

## Per-round verification

| Round | Verify |
|-------|--------|
| 1 Network/KMS/SSM | `aws ssm get-parameters-by-path --path /data-platform/nonprod --recursive --region us-east-2` |
| 2 Storage | `aws s3 ls \| grep dp-nonprod`; `aws s3tables list-table-buckets --region us-east-2` |
| 3 Catalog/LF | `aws glue get-databases --region us-east-2`; `aws lakeformation list-resources --region us-east-2` |
| 4 Glue ETL | `aws glue start-job-run --job-name dp-nonprod-bronze-to-silver --region us-east-2` then check run status |
| 5 Athena | Run named query `dp-nonprod-create-gold-events-daily-view` in workgroup `dp-nonprod-wg` |
| 6 Aurora | Connect with the master secret; `CREATE EXTENSION vector;` run a `<->` similarity query |

All resource identifiers are published under `/data-platform/nonprod/*` in SSM
for apps and jobs to consume.
