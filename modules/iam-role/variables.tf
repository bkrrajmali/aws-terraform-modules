variable "name" {
  type = string
}

variable "description" {
  type    = string
  default = null
}

variable "assume_role_policy" {
  description = "Trust policy as JSON (jsonencode({...}))."
  type        = string
}

variable "policy_arns" {
  description = "Managed policy ARNs to attach."
  type        = list(string)
  default     = []
}

variable "tags" {
  type    = map(string)
  default = {}
}
