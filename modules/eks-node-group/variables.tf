variable "cluster_name" {
  type = string
}

variable "node_group_name" {
  type = string
}

variable "node_role_arn" {
  description = "IAM role the nodes run as (module iam-role output role_arn)."
  type        = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "kubernetes_version" {
  description = "Same as the cluster or up to 2 minor versions behind it, never ahead."
  type        = string
}

variable "ami_type" {
  type    = string
  default = "AL2023_x86_64_STANDARD"
}

variable "instance_types" {
  type = list(string)
}

variable "disk_size" {
  description = "Node disk in GiB."
  type        = number
  default     = 30
}

variable "min_size" {
  type = number
}

variable "max_size" {
  type = number
}

variable "desired_size" {
  description = "Only used at creation; later changes are ignored. Raise min_size to force a scale-up."
  type        = number
}

variable "labels" {
  description = "Kubernetes node labels."
  type        = map(string)
  default     = {}
}

variable "tags" {
  type    = map(string)
  default = {}
}
