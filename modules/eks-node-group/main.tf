# One managed node group. Call the module once per group (system, user, ...).
resource "aws_eks_node_group" "node_group" {
  cluster_name    = var.cluster_name
  node_group_name = var.node_group_name
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids
  version         = var.kubernetes_version
  ami_type        = var.ami_type
  instance_types  = var.instance_types
  disk_size       = var.disk_size
  labels          = var.labels
  tags            = var.tags

  scaling_config {
    desired_size = var.desired_size
    min_size     = var.min_size
    max_size     = var.max_size
  }

  # Left to the autoscaler / manual scaling after creation.
  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}
