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
