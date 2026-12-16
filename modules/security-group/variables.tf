variable "name" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "ssh_cidr" {
  description = "Who may SSH in, e.g. your own IP as 203.0.113.10/32."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
