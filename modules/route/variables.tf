variable "route_table_id" {
  type = string
}

variable "destination_cidr_block" {
  type = string
}

variable "internet_gateway_id" {
  description = "Set exactly one of internet_gateway_id, nat_gateway_id and vpc_peering_connection_id."
  type        = string
  default     = null
}

variable "nat_gateway_id" {
  type    = string
  default = null
}

variable "vpc_peering_connection_id" {
  type    = string
  default = null
}
