output "cluster_name" {
  value = var.cluster_name
}
# TODO : cluster_endpoint, cluster_certificate_authority_data, oidc_provider_arn, node_role_arn
# AJOUT : oidc_provider_arn inutile ici, on utilise Pod Identity comme dans le cours
output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority_data" {
  value = aws_eks_cluster.this.certificate_authority[0].data
}

output "node_role_arn" {
  value = aws_iam_role.node.arn
}
