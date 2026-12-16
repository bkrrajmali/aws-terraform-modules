variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "routes" {
  description = "Set gateway_id (internet gateway) or nat_gateway_id on each route, not both."
  type = list(object({
    cidr_block     = string
    gateway_id     = optional(string)
    nat_gateway_id = optional(string)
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
