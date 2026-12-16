# Lets an EC2 instance use an IAM role.
resource "aws_iam_instance_profile" "this" {
  name = var.name
  role = var.role_name
  tags = var.tags
}
