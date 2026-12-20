output "host" {
  value = aws_db_instance.db.address
}

output "port" {
  value = aws_db_instance.db.port
}

output "db_name" {
  value = aws_db_instance.db.db_name
}

output "secret_name" {
  description = "Secrets Manager secret holding username and password."
  value       = aws_secretsmanager_secret.db.name
}

output "secret_arn" {
  value = aws_secretsmanager_secret.db.arn
}

output "security_group_id" {
  value = aws_security_group.db.id
}

output "identifier" {
  description = "DB instance identifier (the CloudWatch DBInstanceIdentifier dimension)."
  value       = aws_db_instance.db.identifier
}

output "arn" {
  value = aws_db_instance.db.arn
}

output "resource_id" {
  description = "Stable resource ID, used in rds-db:connect IAM policies: arn:aws:rds-db:<region>:<account>:dbuser:<resource_id>/<user>."
  value       = aws_db_instance.db.resource_id
}

output "parameter_group_name" {
  value = try(aws_db_parameter_group.db[0].name, null)
}

output "monitoring_role_arn" {
  value = aws_db_instance.db.monitoring_role_arn
}
