variable "name" {
  description = "Prefix for alarm names (<name>-<key>), the topic (<name>-alarms) and the dashboard (<name>)."
  type        = string
}

# ---------- Notifications ----------

variable "create_sns_topic" {
  description = "true creates <name>-alarms. false uses sns_topic_arn (or sends nothing when that is null)."
  type        = bool
  default     = true
}

variable "sns_topic_name" {
  type    = string
  default = null
}

variable "sns_topic_arn" {
  description = "Existing topic to notify when create_sns_topic is false."
  type        = string
  default     = null
}

variable "sns_kms_master_key_id" {
  description = "Customer managed KMS key for the topic. Not the AWS-managed alias/aws/sns key: CloudWatch can't publish to topics encrypted with it."
  type        = string
  default     = null
}

variable "alarm_emails" {
  description = "Email addresses subscribed to the topic. Each must confirm the subscription email."
  type        = list(string)
  default     = []
}

variable "send_ok_notifications" {
  description = "true also notifies when an alarm recovers (OK)."
  type        = bool
  default     = true
}

# ---------- Alarms ----------

variable "metric_alarms" {
  description = "Metric alarms keyed by short name (alarm name = <name>-<key>)."
  type = map(object({
    description         = optional(string)
    namespace           = string
    metric_name         = string
    dimensions          = optional(map(string), {})
    statistic           = optional(string, "Average")
    extended_statistic  = optional(string) # e.g. p99; replaces statistic
    unit                = optional(string)
    period              = optional(number, 60)
    evaluation_periods  = optional(number, 3)
    datapoints_to_alarm = optional(number)
    comparison_operator = string
    threshold           = number
    treat_missing_data  = optional(string, "missing")
  }))
  default = {}

  validation {
    condition = alltrue([for a in values(var.metric_alarms) : contains([
      "GreaterThanOrEqualToThreshold", "GreaterThanThreshold", "LessThanThreshold", "LessThanOrEqualToThreshold",
    ], a.comparison_operator)])
    error_message = "comparison_operator must be GreaterThanOrEqualToThreshold, GreaterThanThreshold, LessThanThreshold or LessThanOrEqualToThreshold."
  }

  validation {
    condition     = alltrue([for a in values(var.metric_alarms) : contains(["missing", "ignore", "breaching", "notBreaching"], a.treat_missing_data)])
    error_message = "treat_missing_data must be missing, ignore, breaching or notBreaching."
  }
}

variable "composite_alarms" {
  description = "Composite alarms keyed by short name. alarm_rule uses full alarm names, e.g. ALARM(\"<name>-cpu\") AND ALARM(\"other-alarm\")."
  type = map(object({
    description = optional(string)
    alarm_rule  = string
  }))
  default = {}
}

# ---------- Dashboard ----------

variable "dashboard_widgets" {
  description = "CloudWatch dashboard widgets (the widgets array of a dashboard body). null creates no dashboard. A property value \"__ALARMS__\" becomes the list of this module's alarm ARNs."
  type        = any
  default     = null
}

variable "dashboard_name" {
  description = "Defaults to name."
  type        = string
  default     = null
}

# ---------- Tracing ----------

variable "xray_sampling_rules" {
  description = "X-Ray sampling rules keyed by rule name (at most 32 characters)."
  type = map(object({
    priority       = number
    fixed_rate     = number
    reservoir_size = optional(number, 0)
    url_path       = optional(string, "*")
    host           = optional(string, "*")
    http_method    = optional(string, "*")
    service_type   = optional(string, "*")
    service_name   = optional(string, "*")
    resource_arn   = optional(string, "*")
  }))
  default = {}

  validation {
    condition     = alltrue([for k in keys(var.xray_sampling_rules) : length(k) <= 32])
    error_message = "X-Ray rule names can be at most 32 characters."
  }
}

variable "tags" {
  type    = map(string)
  default = {}
}
