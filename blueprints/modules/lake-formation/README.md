# lake-formation module

Governs the medallion data lake with Lake Formation using **named-resource
grants** (no tag-based access control). It:

- registers the **bronze** S3 location and grants the **producer** principals
  (the Glue job role) DB-level + data-location access;
- grants the **query** principals (analyst roles) read access on the bronze and
  gold-views Glue catalog databases;
- **registers the S3 Tables federated catalog** (`s3tablescatalog`) with Lake
  Formation (`aws_lakeformation_resource` with `with_federation = true`) and
  grants the query principals `DESCRIBE`/`SELECT` on the federated silver/gold
  namespaces.

## Access paths (why the grants are split)

- **Glue writes silver/gold via the native S3 Tables catalog** using IAM
  `s3tables:*` (see the `glue-etl` module) — it does **not** go through Lake
  Formation, so producers need no LF grant on silver/gold.
- **Athena reads silver/gold via the federated `s3tablescatalog`**, which *is*
  governed by Lake Formation — so the query principals need the federated grants
  this module creates. Because the bootstrap stack clears the default
  "Super" IAM-allowed-principals grant, these explicit grants are required.

## S3 Tables federation (codified, not manual)

The federated Glue catalog `s3tablescatalog` has **no Terraform resource** (AWS
provider v5.x), so it is created once per account+region by a `terraform_data`
`local-exec` in the **bootstrap** stack
(`environments/bootstrap/s3tables-federation.tf`) — which runs with admin
credentials. This module then **registers** that catalog with Lake Formation and
grants on it. No manual script is required; apply bootstrap before the data
platform stack (the usual order).
