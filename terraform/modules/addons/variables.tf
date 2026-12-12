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
