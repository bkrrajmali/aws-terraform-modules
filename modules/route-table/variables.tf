variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "routes" {
  description = "Set exactly one of gateway_id (internet gateway), nat_gateway_id and vpc_peering_connection_id on each route. Leave routes empty to manage them with the route module instead."
  type = list(object({
    cidr_block                = string
    gateway_id                = optional(string)
    nat_gateway_id            = optional(string)
    vpc_peering_connection_id = optional(string)
  }))
  default = []
}

variable "subnet_ids" {
  description = "Subnets that use this route table."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
