variable "cluster_name" {
  type = string
}

variable "principal_arn" {
  description = "IAM user or role ARN."
  type        = string
}

variable "policy_arn" {
  description = "EKS access policy, e.g. arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy. null = none (use kubernetes_groups + RBAC)."
  type        = string
  default     = null
}

variable "namespaces" {
  description = "Limit policy_arn to these namespaces. null = whole cluster."
  type        = list(string)
  default     = null
}

variable "kubernetes_groups" {
  description = "Kubernetes groups to map the principal to."
  type        = list(string)
  default     = null
}

variable "tags" {
  type    = map(string)
  default = null
}
