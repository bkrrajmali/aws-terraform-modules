variable "name" {
  type = string
}

variable "ami" {
  description = "AMI ID."
  type        = string
}

variable "instance_type" {
  type = string
}

variable "key_name" {
  description = "Key pair name (module key-pair output key_name)."
  type        = string
}

variable "vpc_security_group_ids" {
  type = list(string)
}

variable "subnet_id" {
  type = string
}

variable "associate_public_ip_address" {
  type = bool
}

variable "volume_size" {
  description = "Root disk in GiB."
  type        = number
}

variable "tags" {
  type    = map(string)
  default = {}
}
