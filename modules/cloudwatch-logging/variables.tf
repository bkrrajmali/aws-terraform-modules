variable "log_groups" {
  description = "Log groups to create, keyed by a short name. Create them before the service that writes to them, so retention applies from the first event."
  type = map(object({
    name              = string
    retention_in_days = optional(number, 30)
    kms_key_id        = optional(string)
    log_group_class   = optional(string, "STANDARD") # STANDARD or INFREQUENT_ACCESS
  }))
  default = {}

  validation {
    condition = alltrue([for g in values(var.log_groups) : contains(
      [0, 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653],
    g.retention_in_days)])
    error_message = "retention_in_days must be a CloudWatch Logs value: 1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288 or 3653 (0 = never expire)."
  }
}

variable "query_definitions" {
  description = "Saved Logs Insights queries. log_group_keys point at log_groups of this module; log_group_names at any other group."
  type = map(object({
    name            = string # shown under Logs Insights > Saved queries; use folder/name to group them
    query           = string
    log_group_keys  = optional(list(string), [])
    log_group_names = optional(list(string), [])
  }))
  default = {}
}

variable "metric_filters" {
  description = "Log-based metrics, keyed by filter name. Give log_group_key (a group of this module) or log_group_name. dimensions and default_value can't be used together."
  type = map(object({
    log_group_key    = optional(string)
    log_group_name   = optional(string)
    pattern          = string
    metric_name      = string
    metric_namespace = string
    metric_value     = optional(string, "1")
    default_value    = optional(number)
    unit             = optional(string)
    dimensions       = optional(map(string))
  }))
  default = {}

  validation {
    condition     = alltrue([for f in values(var.metric_filters) : (f.log_group_key != null) != (f.log_group_name != null)])
    error_message = "Each metric filter needs exactly one of log_group_key or log_group_name."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
