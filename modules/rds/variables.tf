variable "name" {
  description = "Name of the database instance and prefix for what goes with it."
  type        = string
}

variable "db_name" {
  description = "Database created inside the instance."
  type        = string
}

variable "username" {
  type = string
}

variable "engine_version" {
  description = "PostgreSQL major version, e.g. 17. AWS picks the minor version."
  type        = string
}

variable "instance_class" {
  type    = string
  default = "db.t4g.micro"
}

variable "allocated_storage" {
  description = "Disk in GiB."
  type        = number
  default     = 20
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  description = "Subnets in at least two availability zones: private ones, or public ones when publicly_accessible is true."
  type        = list(string)
}

variable "allowed_security_group_id" {
  description = "The only security group that may connect, e.g. module eks-cluster output cluster_security_group_id."
  type        = string
}

variable "publicly_accessible" {
  description = "true gives the database a public address. Needs public subnet_ids and allowed_cidr_blocks."
  type        = bool
  default     = false
}

variable "allowed_cidr_blocks" {
  description = "Extra IPv4 ranges that may connect on 5432, e.g. [\"203.0.113.10/32\"]. Keep them as narrow as possible."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.allowed_cidr_blocks : can(cidrnetmask(c)) && c != "0.0.0.0/0"])
    error_message = "Each entry must be an IPv4 CIDR such as 203.0.113.10/32, and 0.0.0.0/0 is not allowed."
  }
}

variable "multi_az" {
  description = "true keeps a standby copy in a second zone, at about twice the cost."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Days to keep automatic backups."
  type        = number
  default     = 1
}

variable "skip_final_snapshot" {
  description = "true deletes the data for good on destroy. Only for practice databases."
  type        = bool
  default     = false
}

variable "secret_recovery_days" {
  description = "Days a deleted password can be restored (7 to 30). 0 deletes it at once, so the same name can be used again."
  type        = number
  default     = 7
}

variable "password_version" {
  description = "Raise by 1 to create a new password."
  type        = number
  default     = 1
}

variable "tags" {
  type    = map(string)
  default = {}
}

# ---------- Optional: storage, protection, parameters ----------

variable "max_allocated_storage" {
  description = "Upper limit in GiB for storage autoscaling. null turns autoscaling off."
  type        = number
  default     = null
}

variable "deletion_protection" {
  description = "true blocks deleting the database until it is turned off again."
  type        = bool
  default     = false
}

variable "parameters" {
  description = "PostgreSQL parameters, e.g. { log_min_duration_statement = { value = \"1000\" } }. Non-empty creates a parameter group. apply_method: immediate (dynamic parameters) or pending-reboot (static ones)."
  type = map(object({
    value        = string
    apply_method = optional(string, "immediate")
  }))
  default = {}
}

# ---------- Optional: access and observability ----------

variable "iam_database_authentication_enabled" {
  description = "true lets database users log in with short-lived IAM tokens (GRANT rds_iam TO <user>)."
  type        = bool
  default     = false
}

variable "monitoring_interval" {
  description = "Enhanced Monitoring interval in seconds: 0 (off), 1, 5, 10, 15, 30 or 60."
  type        = number
  default     = 0

  validation {
    condition     = contains([0, 1, 5, 10, 15, 30, 60], var.monitoring_interval)
    error_message = "monitoring_interval must be one of 0, 1, 5, 10, 15, 30, 60."
  }
}

variable "monitoring_role_arn" {
  description = "Existing Enhanced Monitoring role. null with monitoring_interval > 0 creates one."
  type        = string
  default     = null
}

variable "performance_insights_enabled" {
  description = "true turns on Performance Insights (needed for Database Insights and the DBLoad metrics)."
  type        = bool
  default     = false
}

variable "performance_insights_retention_period" {
  description = "Days to keep Performance Insights data: 7 (free tier) or 465 (needed for Database Insights advanced)."
  type        = number
  default     = 7
}

variable "database_insights_mode" {
  description = "null (leave as AWS default), standard or advanced. advanced costs extra and needs performance_insights_enabled with 465 days retention."
  type        = string
  default     = null

  validation {
    condition     = var.database_insights_mode == null || contains(["standard", "advanced"], coalesce(var.database_insights_mode, "x"))
    error_message = "database_insights_mode must be null, standard or advanced."
  }
}

variable "enabled_cloudwatch_logs_exports" {
  description = "Logs to send to CloudWatch Logs, e.g. [\"postgresql\", \"upgrade\"]. Create the log groups /aws/rds/instance/<name>/<log> first to control retention."
  type        = list(string)
  default     = []
}
