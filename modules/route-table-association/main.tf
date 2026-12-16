# One subnet. The route-table module's `subnet_ids` input does the same for many.
resource "aws_route_table_association" "this" {
  subnet_id      = var.subnet_id
  route_table_id = var.route_table_id
}
