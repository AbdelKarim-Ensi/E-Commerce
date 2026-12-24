output "cluster_name" {
  # AJOUT : dépend du node group pour que les add-ons attendent les nœuds
  # value = var.cluster_name
  value = aws_eks_node_group.system.cluster_name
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

# AJOUT
output "cluster_security_group_id" {
  value = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}
