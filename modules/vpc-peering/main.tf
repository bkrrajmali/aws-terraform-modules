# Private connection between two VPCs in the same account and region.
# Each side still needs a route to the other.
resource "aws_vpc_peering_connection" "this" {
  vpc_id      = var.vpc_id
  peer_vpc_id = var.peer_vpc_id
  auto_accept = true
  tags        = merge(var.tags, { Name = var.name })
}
