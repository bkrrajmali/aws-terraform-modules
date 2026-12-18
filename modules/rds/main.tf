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

  allocated_storage = var.allocated_storage
  storage_type      = "gp3"
  storage_encrypted = true

  db_subnet_group_name   = aws_db_subnet_group.db.name
  vpc_security_group_ids = [aws_security_group.db.id]
  publicly_accessible    = var.publicly_accessible
  multi_az               = var.multi_az

  backup_retention_period   = var.backup_retention_period
  skip_final_snapshot       = var.skip_final_snapshot
  final_snapshot_identifier = var.skip_final_snapshot ? null : "${var.name}-final"
  apply_immediately         = true
}
