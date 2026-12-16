resource "aws_route_table" "route_table" {
  vpc_id = var.vpc_id

  dynamic "route" {
    for_each = var.routes

    content {
      cidr_block     = route.value.cidr_block
      gateway_id     = route.value.gateway_id
      nat_gateway_id = route.value.nat_gateway_id

      vpc_peering_connection_id = route.value.vpc_peering_connection_id
    }
  }

  tags = merge(var.tags, { Name = var.name })
}

resource "aws_route_table_association" "association" {
  count = length(var.subnet_ids)

  subnet_id      = var.subnet_ids[count.index]
  route_table_id = aws_route_table.route_table.id
}
