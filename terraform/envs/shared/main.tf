module "ecr" {
  source = "../../modules/ecr"

  # AJOUT : "migrations" (image database/)
  # repositories = ["identity", "catalog", "order", "notification", "storefront"]
  repositories = ["identity", "catalog", "order", "notification", "storefront", "migrations"]
}
