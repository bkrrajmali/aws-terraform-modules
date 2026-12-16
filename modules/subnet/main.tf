# One tier of subnets (public, private, database...), one subnet per CIDR.
# Call the module once per tier.
resource "aws_subnet" "subnet" {
  count = length(var.cidr_blocks)

  vpc_id                  = var.vpc_id
  cidr_block              = var.cidr_blocks[count.index]
  availability_zone       = var.azs[count.index]
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(var.tags, var.subnet_tags, { Name = "${var.name}-${count.index + 1}" })
}
