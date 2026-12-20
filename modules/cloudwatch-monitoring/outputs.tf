output "sns_topic_arn" {
  description = "Topic the alarms notify (created or given), or null."
  value       = local.topic_arn
}

output "metric_alarm_arns" {
  value = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.arn }
}

output "metric_alarm_names" {
  value = { for k, a in aws_cloudwatch_metric_alarm.this : k => a.alarm_name }
}

output "composite_alarm_arns" {
  value = { for k, a in aws_cloudwatch_composite_alarm.this : k => a.arn }
}

output "all_alarm_arns" {
  description = "Every alarm of this module, metric and composite (for alarm-status widgets elsewhere)."
  value       = local.all_alarm_arns
}

output "dashboard_name" {
  value = try(aws_cloudwatch_dashboard.this[0].dashboard_name, null)
}

output "dashboard_url" {
  value = length(aws_cloudwatch_dashboard.this) == 0 ? null : "https://${data.aws_region.current.region}.console.aws.amazon.com/cloudwatch/home?region=${data.aws_region.current.region}#dashboards/dashboard/${local.dashboard_name}"
}

output "xray_sampling_rule_arns" {
  value = { for k, r in aws_xray_sampling_rule.this : k => r.arn }
}

output "metric_alarms" {
  description = "Map of key => { name, arn, threshold } for every metric alarm."
  value       = { for k, a in aws_cloudwatch_metric_alarm.this : k => { name = a.alarm_name, arn = a.arn, threshold = a.threshold } }
}

output "dashboard_body" {
  description = "Rendered dashboard JSON (with __ALARMS__ replaced), or null."
  value       = try(aws_cloudwatch_dashboard.this[0].dashboard_body, null)
}

output "email_subscriptions" {
  description = "Email addresses subscribed to the topic created here."
  value       = [for s in aws_sns_topic_subscription.email : s.endpoint]
}
