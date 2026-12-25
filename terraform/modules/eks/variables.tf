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
  default = ["m7i-flex.large"]
}

variable "tags" {
  type    = map(string)
  default = {}
}

# AJOUT : restreindre à ton IP (x.x.x.x/32) si possible
variable "public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}
