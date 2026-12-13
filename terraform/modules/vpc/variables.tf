variable "name" {
  type        = string
  description = "Nom de l'environnement (dev, staging, prod)."
}

variable "cluster_name" {
  type        = string
  description = "Nom du cluster EKS, utilisé pour l'étiquette de découverte Karpenter."
}

variable "vpc_cidr" {
  type        = string
  description = "CIDR du VPC, un /16."

  validation {
    condition     = endswith(var.vpc_cidr, "/16")
    error_message = "Le plan d'adressage suppose un VPC en /16."
  }
}

variable "azs" {
  type        = list(string)
  description = "Zones de disponibilité (3 attendues)."
}

variable "single_nat_gateway" {
  type        = bool
  description = "true : une seule NAT (dev, staging). false : une par zone (prod)."
}

variable "tags" {
  type    = map(string)
  default = {}
}
