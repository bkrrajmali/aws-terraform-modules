variable "vpc_name" {
  description = "Name tag of the VPC."
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block, e.g. 10.0.0.0/16."
  type        = string
}

variable "enable_dns_support" {
  type    = bool
  default = true
}

variable "enable_dns_hostnames" {
  description = "EKS nodes need this to register with the cluster."
  type        = bool
  default     = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
