output "node_group_arn" {
  value = aws_eks_node_group.node_group.arn
}

output "node_group_name" {
  value = aws_eks_node_group.node_group.node_group_name
}

output "cluster_name" {
  description = "Same value as the input, but using it makes the caller wait for the nodes (e.g. the coredns add-on)."
  value       = aws_eks_node_group.node_group.cluster_name
}
