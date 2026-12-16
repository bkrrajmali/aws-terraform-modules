# depends_on: whatever uses the role waits until its policies are attached, and
# on destroy the policies stay attached until that resource is gone. EKS needs
# both, or it can't clean up its network interfaces.
output "role_arn" {
  value      = aws_iam_role.role.arn
  depends_on = [aws_iam_role_policy_attachment.policy]
}

output "role_name" {
  value      = aws_iam_role.role.name
  depends_on = [aws_iam_role_policy_attachment.policy]
}
