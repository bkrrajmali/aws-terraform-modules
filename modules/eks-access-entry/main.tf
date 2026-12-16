# Gives one IAM user/role access to the cluster.
resource "aws_eks_access_entry" "entry" {
  cluster_name      = var.cluster_name
  principal_arn     = var.principal_arn
  kubernetes_groups = var.kubernetes_groups
  tags              = var.tags
}

resource "aws_eks_access_policy_association" "policy" {
  count = var.policy_arn == null ? 0 : 1

  cluster_name  = var.cluster_name
  principal_arn = aws_eks_access_entry.entry.principal_arn
  policy_arn    = var.policy_arn

  access_scope {
    type       = var.namespaces == null ? "cluster" : "namespace"
    namespaces = var.namespaces
  }
}
