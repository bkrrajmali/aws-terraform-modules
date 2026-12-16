variable "name" {
  type = string
}

variable "description" {
  description = "Changing this replaces the group."
  type        = string
}

variable "vpc_id" {
  type = string
}

variable "ingress" {
  description = "Inbound TCP rules. The key is the rule's description, e.g. { \"Web from office\" = { port = 443, cidr = \"203.0.113.10/32\" } }."
  type = map(object({
    port = number
    cidr = string
  }))
  default = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
