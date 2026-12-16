variable "name" {
  type = string
}

variable "allocation_id" {
  description = "Elastic IP allocation ID (module elastic-ip output allocation_id)."
  type        = string
}

variable "subnet_id" {
  description = "A PUBLIC subnet. The caller should also set depends_on = [<internet gateway module>]."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
