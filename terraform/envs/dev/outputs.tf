output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "data_subnet_ids" {
  value = module.vpc.data_subnet_ids
}

# AJOUT : commande pour configurer kubectl
output "configure_kubectl" {
  value = "aws eks --region ${var.region} update-kubeconfig --name ${module.eks.cluster_name}"
}

# AJOUT : utilisés par scripts/apply-manifests.sh
output "cluster_name" {
  value = module.eks.cluster_name
}

output "karpenter_node_role_name" {
  value = var.enable_karpenter ? module.karpenter[0].node_role_name : null
}

output "amp_remote_write_url" {
  value = var.enable_observability ? module.observability[0].amp_remote_write_url : null
}

output "db_endpoint" {
  value = module.dataplane.db_endpoint
}
