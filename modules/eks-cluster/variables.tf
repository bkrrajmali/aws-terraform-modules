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

variable "public_access_cidrs" {
  description = "CIDRs allowed to reach the public API endpoint, e.g. [\"203.0.113.10/32\"]. Ignored when endpoint_public_access is false."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enabled_cluster_log_types" {
  description = "Control-plane logs to send to CloudWatch: api, audit, authenticator, controllerManager, scheduler. [] turns logging off."
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for t in var.enabled_cluster_log_types : contains(["api", "audit", "authenticator", "controllerManager", "scheduler"], t)])
    error_message = "Allowed log types: api, audit, authenticator, controllerManager, scheduler."
  }
}

variable "cluster_log_retention_days" {
  description = "Retention for /aws/eks/<cluster>/cluster when logs are enabled. null leaves the log group to EKS (never expires)."
  type        = number
  default     = null
}
