# Monitoring for one application or scope: an SNS topic (or an existing one),
# metric alarms, composite alarms, a dashboard and X-Ray sampling rules.
# Alarm and composite names are "<name>-<key>".

data "aws_region" "current" {}

# ---------- Notifications ----------

resource "aws_sns_topic" "this" {
  count = var.create_sns_topic ? 1 : 0

  name              = coalesce(var.sns_topic_name, "${var.name}-alarms")
  kms_master_key_id = var.sns_kms_master_key_id
  tags              = var.tags
}

resource "aws_sns_topic_subscription" "email" {
  for_each = var.create_sns_topic ? toset(var.alarm_emails) : toset([])

  topic_arn = aws_sns_topic.this[0].arn
  protocol  = "email"
  endpoint  = each.value
}

locals {
  topic_arn     = var.create_sns_topic ? aws_sns_topic.this[0].arn : var.sns_topic_arn
  alarm_actions = local.topic_arn == null ? [] : [local.topic_arn]
  ok_actions    = var.send_ok_notifications ? local.alarm_actions : []
}

# ---------- Alarms ----------

resource "aws_cloudwatch_metric_alarm" "this" {
  for_each = var.metric_alarms

  alarm_name          = "${var.name}-${each.key}"
  alarm_description   = each.value.description
  namespace           = each.value.namespace
  metric_name         = each.value.metric_name
  dimensions          = each.value.dimensions
  statistic           = each.value.extended_statistic == null ? each.value.statistic : null
  extended_statistic  = each.value.extended_statistic
  unit                = each.value.unit
  period              = each.value.period
  evaluation_periods  = each.value.evaluation_periods
  datapoints_to_alarm = each.value.datapoints_to_alarm
  comparison_operator = each.value.comparison_operator
  threshold           = each.value.threshold
  treat_missing_data  = each.value.treat_missing_data
  alarm_actions       = local.alarm_actions
  ok_actions          = local.ok_actions
  tags                = var.tags
}

resource "aws_cloudwatch_composite_alarm" "this" {
  for_each = var.composite_alarms

  alarm_name        = "${var.name}-${each.key}"
  alarm_description = each.value.description
  alarm_rule        = each.value.alarm_rule
  alarm_actions     = local.alarm_actions
  ok_actions        = local.ok_actions
  tags              = var.tags

  depends_on = [aws_cloudwatch_metric_alarm.this]
}

# ---------- Dashboard ----------
# Any widget property set to "__ALARMS__" is replaced with the ARNs of every
# alarm this module creates (handy for an alarm-status widget).

locals {
  all_alarm_arns = concat(
    [for a in aws_cloudwatch_metric_alarm.this : a.arn],
    [for a in aws_cloudwatch_composite_alarm.this : a.arn],
  )
  dashboard_name = coalesce(var.dashboard_name, var.name)
}

resource "aws_cloudwatch_dashboard" "this" {
  count = var.dashboard_widgets == null ? 0 : 1

  dashboard_name = local.dashboard_name
  dashboard_body = replace(jsonencode({ widgets = var.dashboard_widgets }), "\"__ALARMS__\"", jsonencode(local.all_alarm_arns))
}

# ---------- Tracing ----------

resource "aws_xray_sampling_rule" "this" {
  for_each = var.xray_sampling_rules

  rule_name      = each.key
  priority       = each.value.priority
  version        = 1
  reservoir_size = each.value.reservoir_size
  fixed_rate     = each.value.fixed_rate
  url_path       = each.value.url_path
  host           = each.value.host
  http_method    = each.value.http_method
  service_type   = each.value.service_type
  service_name   = each.value.service_name
  resource_arn   = each.value.resource_arn
  tags           = var.tags
}
