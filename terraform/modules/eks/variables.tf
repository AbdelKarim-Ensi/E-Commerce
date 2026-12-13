variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type        = string
  description = "Version EKS supportée au moment du provisionnement (vérifier dans la doc AWS)."
}

variable "vpc_id" {
  type = string
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "system_node_instance_types" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
