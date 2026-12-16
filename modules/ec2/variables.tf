variable "name" {
  type = string
}

variable "ami" {
  description = "AMI ID."
  type        = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  description = "Key pair name (module key-pair output key_name). null = no SSH key, e.g. when you use Session Manager."
  type        = string
  default     = null
}

variable "vpc_security_group_ids" {
  type = list(string)
}

variable "subnet_id" {
  type = string
}

variable "associate_public_ip_address" {
  type = bool
}

variable "volume_size" {
  description = "Root disk in GiB."
  type        = number
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "iam_instance_profile" {
  description = "Module iam-instance-profile output name. null = no AWS access."
  type        = string
  default     = null
}

variable "user_data" {
  description = "Script that runs once, on first boot."
  type        = string
  default     = null
}

variable "metadata_hop_limit" {
  description = "Turns on IMDSv2-only. Use 2 if containers on the server need its IAM role, otherwise 1. null = AWS default."
  type        = number
  default     = null
}
