variable "region" {
  type = string
}

variable "project" {
  type    = string
  default = "techgear"
}

variable "environment" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "single_nat_gateway" {
  type = bool
}

variable "kubernetes_version" {
  type    = string
  default = "REPLACE-supported-eks-version"
}

variable "karpenter_capacity_types" {
  type    = list(string)
  default = ["spot"]
}

variable "enable_karpenter" {
  type    = bool
  default = false
}

variable "enable_observability" {
  type    = bool
  default = false
}

variable "tags" {
  type    = map(string)
  default = {}
}

# AJOUT : laisser vide sans domaine Route53 (ExternalDNS désactivé)
variable "domain_name" {
  type    = string
  default = ""
}
