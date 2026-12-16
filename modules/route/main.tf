# One route in an existing route table. Don't combine with the route-table
# module's `routes` input on the same table: the two would overwrite each other.
resource "aws_route" "this" {
  route_table_id         = var.route_table_id
  destination_cidr_block = var.destination_cidr_block
  gateway_id             = var.internet_gateway_id
  nat_gateway_id         = var.nat_gateway_id

  vpc_peering_connection_id = var.vpc_peering_connection_id
}
