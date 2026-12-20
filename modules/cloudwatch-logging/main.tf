# Log groups with bounded retention, saved Logs Insights queries and
# log-based metrics (metric filters), for one application or scope.

resource "aws_cloudwatch_log_group" "this" {
  for_each = var.log_groups

  name              = each.value.name
  retention_in_days = each.value.retention_in_days
  kms_key_id        = each.value.kms_key_id
  log_group_class   = each.value.log_group_class
  tags              = var.tags
}

# ---------- Saved Logs Insights queries ----------

resource "aws_cloudwatch_query_definition" "this" {
  for_each = var.query_definitions

  name         = each.value.name
  query_string = each.value.query
  log_group_names = concat(
    [for k in each.value.log_group_keys : aws_cloudwatch_log_group.this[k].name],
    each.value.log_group_names,
  )
}

# ---------- Log-based metrics ----------

resource "aws_cloudwatch_log_metric_filter" "this" {
  for_each = var.metric_filters

  name           = each.key
  log_group_name = each.value.log_group_key != null ? aws_cloudwatch_log_group.this[each.value.log_group_key].name : each.value.log_group_name
  pattern        = each.value.pattern

  metric_transformation {
    name          = each.value.metric_name
    namespace     = each.value.metric_namespace
    value         = each.value.metric_value
    default_value = each.value.default_value
    unit          = each.value.unit
    dimensions    = each.value.dimensions
  }
}
