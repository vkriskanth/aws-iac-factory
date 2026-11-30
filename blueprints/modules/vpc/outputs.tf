output "vpc_id" {
  value = aws_vpc.main.id
}

output "vpc_cidr" {
  value = aws_vpc.main.cidr_block
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "public_subnet_ids" {
  value = aws_subnet.public[*].id
}

output "db_subnet_group_name" {
  value = aws_db_subnet_group.main.name
}

output "endpoints_security_group_id" {
  description = "SG attached to interface endpoints (reuse for clients needing 443 within VPC)"
  value       = aws_security_group.endpoints.id
}

output "availability_zones" {
  value = local.azs
}
