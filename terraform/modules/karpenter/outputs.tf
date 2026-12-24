# Utilisé par k8s/manifest/ (EC2NodeClass)
# output "node_role_name" { value = ... }

# AJOUT
output "node_role_name" {
  value = aws_iam_role.karpenter_node.name
}
