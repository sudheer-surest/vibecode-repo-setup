# RDS Aurora PostgreSQL Module
# Creates an Aurora Serverless v2 (or provisioned) cluster with:
# - Encryption at rest (KMS CMK)
# - Enhanced monitoring
# - Automated backups
# - Performance Insights (staging/prod)
# - Isolated subnet placement

variable "project_name" { type = string }
variable "environment" { type = string }
variable "vpc_id" { type = string }
variable "private_subnet_ids" { type = list(string), description = "Isolated subnet IDs (no internet)" }
variable "instance_class" { type = string, default = "db.serverless" }
variable "database_name" { type = string, default = "saasdb" }
variable "master_username" { type = string, default = "saasadmin" }
variable "tags" { type = map(string), default = {} }

locals {
  name_prefix = "${var.project_name}-${var.environment}-rds"
  common_tags = merge(var.tags, {
    Project     = var.project_name
    Environment = var.environment
    Service     = "rds"
    ManagedBy   = "terraform"
  })
  is_prod = var.environment == "prod"
}

# KMS key for RDS encryption
resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS ${local.name_prefix}"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = merge(local.common_tags, { Name = "${local.name_prefix}-kms" })
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${local.name_prefix}"
  target_key_id = aws_kms_key.rds.key_id
}

resource "aws_db_subnet_group" "main" {
  name        = "${local.name_prefix}-subnet-group"
  subnet_ids  = var.private_subnet_ids
  description = "Subnet group for ${local.name_prefix} — isolated subnets (no internet)"
  tags        = merge(local.common_tags, { Name = "${local.name_prefix}-subnet-group" })
}

resource "aws_security_group" "rds" {
  name        = "${local.name_prefix}-sg"
  description = "RDS security group — allow only from ECS private subnets"
  vpc_id      = var.vpc_id

  ingress {
    description = "PostgreSQL from private subnets"
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/8"]  # Narrow further to ECS SG in production
  }

  # No egress rule — RDS does not initiate outbound connections

  tags = merge(local.common_tags, { Name = "${local.name_prefix}-sg" })
}

resource "aws_rds_cluster" "main" {
  cluster_identifier      = local.name_prefix
  engine                  = "aurora-postgresql"
  engine_mode             = "provisioned"
  engine_version          = "16.2"
  database_name           = var.database_name
  master_username         = var.master_username
  manage_master_user_password = true  # Secrets Manager managed
  kms_key_id              = aws_kms_key.rds.arn
  storage_encrypted       = true
  db_subnet_group_name    = aws_db_subnet_group.main.name
  vpc_security_group_ids  = [aws_security_group.rds.id]
  backup_retention_period = local.is_prod ? 35 : 7
  deletion_protection     = local.is_prod
  skip_final_snapshot     = !local.is_prod
  final_snapshot_identifier = local.is_prod ? "${local.name_prefix}-final-snapshot" : null
  enabled_cloudwatch_logs_exports = ["postgresql"]
  copy_tags_to_snapshot   = true

  serverlessv2_scaling_configuration {
    max_capacity = local.is_prod ? 16 : 4
    min_capacity = local.is_prod ? 0.5 : 0.5
  }

  tags = merge(local.common_tags, { Name = local.name_prefix })
}

resource "aws_rds_cluster_instance" "main" {
  count               = local.is_prod ? 2 : 1
  identifier          = "${local.name_prefix}-${count.index}"
  cluster_identifier  = aws_rds_cluster.main.id
  instance_class      = var.instance_class
  engine              = aws_rds_cluster.main.engine
  engine_version      = aws_rds_cluster.main.engine_version
  publicly_accessible = false  # Never public
  monitoring_interval = 60     # Enhanced monitoring
  monitoring_role_arn = aws_iam_role.rds_monitoring.arn
  performance_insights_enabled          = local.is_prod
  performance_insights_retention_period = local.is_prod ? 731 : 7
  tags = merge(local.common_tags, { Name = "${local.name_prefix}-${count.index}" })
}

resource "aws_iam_role" "rds_monitoring" {
  name = "${local.name_prefix}-monitoring-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
  tags = local.common_tags
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

# Assertion checks (Terraform 1.8+)
check "rds_not_publicly_accessible" {
  assert {
    condition     = !anytrue([for i in aws_rds_cluster_instance.main : i.publicly_accessible])
    error_message = "RDS instances must never be publicly accessible"
  }
}

check "rds_encrypted" {
  assert {
    condition     = aws_rds_cluster.main.storage_encrypted
    error_message = "RDS cluster storage must be encrypted"
  }
}

output "cluster_endpoint" {
  description = "Writer endpoint for the RDS cluster"
  value       = aws_rds_cluster.main.endpoint
  sensitive   = true
}

output "reader_endpoint" {
  description = "Reader endpoint for the RDS cluster"
  value       = aws_rds_cluster.main.reader_endpoint
  sensitive   = true
}

output "secret_arn" {
  description = "Secrets Manager ARN for the master user credentials"
  value       = aws_rds_cluster.main.master_user_secret[0].secret_arn
}

output "security_group_id" {
  description = "Security group ID for RDS (use in ECS task egress rules)"
  value       = aws_security_group.rds.id
}
