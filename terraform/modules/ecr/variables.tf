variable "prefix" {
  type    = string
  default = "techgear"
}

variable "repositories" {
  type        = list(string)
  description = "Un dépôt ECR par service."
}
