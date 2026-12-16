resource "aws_eip" "eip" {
  domain = "vpc"

  tags = merge(var.tags, { Name = var.name })
}
