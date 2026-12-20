# One PostgreSQL instance, its security group and its password.
# Private by default; set publicly_accessible and allowed_cidr_blocks to reach
# it from outside the VPC (then pass public subnets).

resource "aws_db_subnet_group" "db" {
  # A separate group for public subnets: switching creates the new group first,
  # the database moves into it, then the old group is removed.
  name       = var.publicly_accessible ? "${var.name}-public" : var.name
  subnet_ids = var.subnet_ids
  tags       = var.tags

  lifecycle {
    create_before_destroy = true
  }
}

# ---------- Who may connect ----------

resource "aws_security_group" "db" {
  name_prefix = "${var.name}-"
  description = "PostgreSQL access for ${var.name}"
  vpc_id      = var.vpc_id
  tags        = merge(var.tags, { Name = var.name })

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_vpc_security_group_ingress_rule" "postgres" {
  security_group_id            = aws_security_group.db.id
  description                  = "PostgreSQL from the allowed security group"
  referenced_security_group_id = var.allowed_security_group_id
  from_port                    = 5432
  to_port                      = 5432
  ip_protocol                  = "tcp"
}

# Optional: PostgreSQL from fixed IP ranges, e.g. your desktop's public IP /32
resource "aws_vpc_security_group_ingress_rule" "postgres_cidr" {
  for_each = toset(var.allowed_cidr_blocks)

  security_group_id = aws_security_group.db.id
  description       = "PostgreSQL from ${each.value}"
  cidr_ipv4         = each.value
  from_port         = 5432
  to_port           = 5432
  ip_protocol       = "tcp"
}

# ---------- Password: created once, kept only in Secrets Manager ----------

ephemeral "random_password" "db" {
  length  = 32
  special = false # safe inside a connection URL
}

resource "aws_secretsmanager_secret" "db" {
  name                    = "${var.name}-login"
  description             = "Username and password for ${var.name}"
  recovery_window_in_days = var.secret_recovery_days
  tags                    = var.tags
}

resource "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret.db.id
  secret_string_wo = jsonencode({
    username = var.username
    password = ephemeral.random_password.db.result
  })
  secret_string_wo_version = var.password_version
}

# Read the saved password back, so the database always matches the secret.
ephemeral "aws_secretsmanager_secret_version" "db" {
  secret_id = aws_secretsmanager_secret_version.db.secret_id
}

# ---------- Optional: parameter group ----------

resource "aws_db_parameter_group" "db" {
  count = length(var.parameters) > 0 ? 1 : 0

  name_prefix = "${var.name}-"
  family      = "postgres${split(".", var.engine_version)[0]}"
  description = "Parameters for ${var.name}"
  tags        = var.tags

  dynamic "parameter" {
    for_each = var.parameters

    content {
      name         = parameter.key
      value        = parameter.value.value
      apply_method = parameter.value.apply_method
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# ---------- Optional: Enhanced Monitoring role ----------
# Created only when monitoring_interval > 0 and no monitoring_role_arn is given.

locals {
  create_monitoring_role = var.monitoring_interval > 0 && var.monitoring_role_arn == null
}

resource "aws_iam_role" "monitoring" {
  count = local.create_monitoring_role ? 1 : 0

  name_prefix = "${substr(var.name, 0, 20)}-rds-mon-"
  tags        = var.tags
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Action    = "sts:AssumeRole"
      Principal = { Service = "monitoring.rds.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "monitoring" {
  count = local.create_monitoring_role ? 1 : 0

  role       = aws_iam_role.monitoring[0].name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}

data "aws_partition" "current" {}

# ---------- Database ----------

resource "aws_db_instance" "db" {
  identifier     = var.name
  engine         = "postgres"
  engine_version = var.engine_version
  instance_class = var.instance_class
  tags           = var.tags

  db_name             = var.db_name
  username            = var.username
  password_wo         = jsondecode(ephemeral.aws_secretsmanager_secret_version.db.secret_string).password
  password_wo_version = aws_secretsmanager_secret_version.db.secret_string_wo_version

  allocated_storage     = var.allocated_storage
  max_allocated_storage = var.max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = var.publicly_accessible
  multi_az               = var.multi_az
  parameter_group_name   = length(var.parameters) > 0 ? aws_db_parameter_group.db[0].name : null

  # ---------- Optional observability and access settings (all off by default) ----------
  iam_database_authentication_enabled   = var.iam_database_authentication_enabled
  monitoring_interval                   = var.monitoring_interval
  monitoring_role_arn                   = var.monitoring_interval > 0 ? coalesce(var.monitoring_role_arn, try(aws_iam_role.monitoring[0].arn, null)) : null
  performance_insights_enabled          = var.performance_insights_enabled
  performance_insights_retention_period = var.performance_insights_enabled ? var.performance_insights_retention_period : null
  database_insights_mode                = var.database_insights_mode
  enabled_cloudwatch_logs_exports       = var.enabled_cloudwatch_logs_exports
  deletion_protection                   = var.deletion_protection

  backup_retention_period   = var.backup_retention_period
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name}-final"
  apply_immediately         = true

  depends_on = [aws_iam_role_policy_attachment.monitoring]
}
