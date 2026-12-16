variable "name" {
  description = "Name prefix. Subnets are named <name>-1, <name>-2, ..."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "cidr_blocks" {
  description = "One subnet is created per CIDR."
  type        = list(string)
}

variable "azs" {
  description = "Availability zones, in the same order as cidr_blocks."
  type        = list(string)
}

variable "map_public_ip_on_launch" {
  description = "true for public subnets."
  type        = bool
  default     = false
}

variable "subnet_tags" {
  description = "Extra tags for this tier, e.g. { \"kubernetes.io/role/elb\" = \"1\" } for load balancer discovery."
  type        = map(string)
  default     = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
