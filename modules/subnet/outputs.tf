output "subnet_ids" {
  value = aws_subnet.subnet[*].id
}

output "subnet_arns" {
  value = aws_subnet.subnet[*].arn
}
