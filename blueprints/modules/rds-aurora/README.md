# rds-aurora module — Aurora PostgreSQL Serverless v2 (pgvector)

Private Aurora PostgreSQL Serverless v2 cluster for the RAG vector store. The
master password is generated and stored in **Secrets Manager**
(`manage_master_user_password = true`) encrypted with the secrets CMK; storage
is encrypted with the same key.

## Enable pgvector (one-time, after apply)

pgvector ships with Aurora PostgreSQL >= 15 — no parameter-group change needed.
Connect from inside the VPC (SSM session, bastion, or a Glue Python shell) using
the master secret, then:

```sql
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS rag_chunks (
  id         bigserial PRIMARY KEY,
  content    text,
  embedding  vector(1536)
);

-- Approximate nearest-neighbour index (cosine)
CREATE INDEX ON rag_chunks USING hnsw (embedding vector_cosine_ops);
```

Fetch credentials:

```bash
aws secretsmanager get-secret-value \
  --secret-id "$(aws ssm get-parameter --name /data-platform/nonprod/aurora/secret_arn \
      --query Parameter.Value --output text)" \
  --query SecretString --output text
```

The endpoint, port, database name, and secret ARN are published to SSM under
`/data-platform/<env>/aurora/`.
