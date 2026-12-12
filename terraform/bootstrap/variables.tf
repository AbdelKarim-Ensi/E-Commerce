variable "region" {
  type        = string
  description = "Région AWS (décision à valider)."
}

variable "project" {
  type    = string
  default = "techgear"
}

variable "github_repos" {
  type        = list(string)
  description = "Dépôts GitHub autorisés à assumer le rôle CI, au format org/repo."
  default     = ["AbdelKarim-Ensi/E-Commerce"]
}
