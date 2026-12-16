variable "route_table_id" {
  type = string
}

variable "destination_cidr_block" {
  type = string
}

variable "internet_gateway_id" {
  description = "Set this or nat_gateway_id, not both."
  type        = string
  default     = null
}

variable "nat_gateway_id" {
  type    = string
  default = null
}
