output "log_group_names" {
  description = "Map of key => log group name."
  value       = { for k, g in aws_cloudwatch_log_group.this : k => g.name }
}

output "log_group_arns" {
  value = { for k, g in aws_cloudwatch_log_group.this : k => g.arn }
}

output "query_definition_ids" {
  value = { for k, q in aws_cloudwatch_query_definition.this : k => q.query_definition_id }
}

output "metric_filter_names" {
  value = keys(aws_cloudwatch_log_metric_filter.this)
}
