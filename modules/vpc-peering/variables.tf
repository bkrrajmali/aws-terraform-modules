variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "peer_vpc_id" {
  description = "The other VPC. Its CIDR must not overlap with this one."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
