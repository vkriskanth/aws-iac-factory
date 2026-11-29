# lake-formation module

Registers the bronze S3 location with Lake Formation, creates a governance
LF-Tag, and grants data-access principals database + data-location permissions.

## S3 Tables federation (one-time, manual)

Silver/gold live in **S3 Tables**. To query them from Glue/Athena they must be
exposed through the federated Glue catalog `s3tablescatalog`, which is governed
by Lake Formation. The AWS provider has **no resource** for this federated
catalog, so it is enabled once per account+region with the bundled script:

```bash
AWS_REGION=us-east-2 blueprints/modules/lake-formation/scripts/enable-s3tables-integration.sh
```

Run it as the `data-platform-deployer` role (or an admin) **after** the S3 Tables
bucket exists (Round 2) and **before** running Glue jobs that write silver
(Round 4). See [data-platform-s3tables-integration-risk] in project memory.
