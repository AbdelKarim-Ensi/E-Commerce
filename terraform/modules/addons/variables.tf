variable "cluster_name" {
  type = string
}

variable "domain_name" {
  type        = string
  description = "Domaine géré par ExternalDNS (Route53)."
}

variable "enable_externaldns" {
  type    = bool
  default = true
}

# AJOUT
variable "vpc_id" {
  type = string
}

variable "region" {
  type = string
}

variable "lbc_policy_ref" {
  type        = string
  description = "Branche ou tag Git de la policy IAM du LBC (épingler un tag après le premier test)."
  default     = "main"
}
