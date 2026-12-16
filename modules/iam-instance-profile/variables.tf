variable "name" {
  type = string
}

variable "role_name" {
  description = "Module iam-role output role_name. The role must trust ec2.amazonaws.com."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
