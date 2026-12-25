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
  description = "Dépôts GitHub autorisés, au format org@org_id/repo@repo_id."
  default     = ["AbdelKarim-Ensi@258670572/E-Commerce@1340681027"]
}
# AJOUT : alerte de budget AWS (voir budget.tf)
variable "budget_email" {
  type        = string
  description = "Email qui reçoit les alertes (via TF_VAR_budget_email, pas dans le dépôt public)."
}

# AJOUT : plafond mensuel
variable "budget_limit_usd" {
  type        = number
  description = "Budget mensuel en USD."
  default     = 30
}
