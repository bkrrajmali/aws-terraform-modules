variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type = string
}

variable "cluster_role_arn" {
  description = "Control plane IAM role. Needs AmazonEKSClusterPolicy (module iam-role output role_arn)."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets for the cluster."
  type        = list(string)
}

variable "endpoint_public_access" {
  description = "Expose the API server publicly (needed for kubectl from your laptop / GitHub runners)."
  type        = bool
  default     = true
}

variable "endpoint_private_access" {
  type    = bool
  default = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
