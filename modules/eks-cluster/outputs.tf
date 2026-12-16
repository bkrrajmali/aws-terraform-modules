output "cluster_id" {
  value = aws_eks_cluster.eks.id
}

output "cluster_name" {
  value = aws_eks_cluster.eks.name
}

output "cluster_arn" {
  value = aws_eks_cluster.eks.arn
}

output "cluster_endpoint" {
  value = aws_eks_cluster.eks.endpoint
}

output "cluster_ca_certificate" {
  value = aws_eks_cluster.eks.certificate_authority[0].data
}

output "kubernetes_version" {
  value = aws_eks_cluster.eks.version
}

output "oidc_issuer_url" {
  value = aws_eks_cluster.eks.identity[0].oidc[0].issuer
}

output "cluster_security_group_id" {
  description = "Security group EKS puts on the control plane and managed nodes. Use it to let the cluster reach a database."
  value       = aws_eks_cluster.eks.vpc_config[0].cluster_security_group_id
}
