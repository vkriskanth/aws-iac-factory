variable "name_prefix" {
  description = "Prefix applied to all resource names/tags"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
}

variable "az_count" {
  description = "Number of Availability Zones to span (private + public subnets per AZ)"
  type        = number
  default     = 2

  validation {
    condition     = var.az_count >= 2 && var.az_count <= 3
    error_message = "az_count must be 2 or 3."
  }
}

variable "enable_nat_gateway" {
  description = "Create a (single) NAT Gateway so private subnets have egress"
  type        = bool
  default     = true
}

variable "interface_endpoint_services" {
  description = "AWS service short-names to expose as VPC interface endpoints in private subnets"
  type        = list(string)
  default = [
    "secretsmanager",
    "ssm",
    "ssmmessages",
    "ec2messages",
    "sts",
    "glue",
    "athena",
    "monitoring",
    "logs",
    "kms",
  ]
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}
