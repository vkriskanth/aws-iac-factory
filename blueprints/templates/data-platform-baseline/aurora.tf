# --- Round 6: Aurora PostgreSQL Serverless v2 (pgvector) + Glue connection ---

# AWS Glue requires the connection's security group to have a self-referencing
# rule allowing all traffic from itself.
resource "aws_security_group" "glue_connection" {
  name        = "${var.name_prefix}-glue-conn"
  description = "Glue connection ENIs (self-referencing, egress to Aurora)"
  vpc_id      = module.vpc.vpc_id
  tags        = local.common_tags
}

resource "aws_vpc_security_group_ingress_rule" "glue_self" {
  security_group_id            = aws_security_group.glue_connection.id
  description                  = "All traffic from self (Glue requirement)"
  referenced_security_group_id = aws_security_group.glue_connection.id
  ip_protocol                  = "-1"
}

resource "aws_vpc_security_group_egress_rule" "glue_all" {
  security_group_id = aws_security_group.glue_connection.id
  description       = "Allow all egress"
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

module "rds_aurora" {
  source = "../../modules/rds-aurora"

  name_prefix          = var.name_prefix
  vpc_id               = module.vpc.vpc_id
  db_subnet_group_name = module.vpc.db_subnet_group_name
  database_name        = var.aurora_database_name
  engine_version       = var.aurora_engine_version
  min_acu              = var.aurora_min_acu
  max_acu              = var.aurora_max_acu
  kms_key_arn          = module.kms.key_arns["secrets"]

  allowed_security_group_ids = [aws_security_group.glue_connection.id]

  tags = local.common_tags
}

# Glue JDBC connection into the VPC so ETL/python-shell jobs can reach Aurora.
resource "aws_glue_connection" "aurora" {
  name            = "${var.name_prefix}-aurora"
  connection_type = "JDBC"

  connection_properties = {
    JDBC_CONNECTION_URL = "jdbc:postgresql://${module.rds_aurora.cluster_endpoint}:${module.rds_aurora.port}/${var.aurora_database_name}"
    SECRET_ID           = module.rds_aurora.master_user_secret_arn
  }

  physical_connection_requirements {
    availability_zone      = module.vpc.availability_zones[0]
    subnet_id              = module.vpc.private_subnet_ids[0]
    security_group_id_list = [aws_security_group.glue_connection.id]
  }

  tags = local.common_tags
}
