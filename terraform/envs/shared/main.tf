module "ecr" {
  source = "../../modules/ecr"

  repositories = ["identity", "catalog", "order", "notification", "storefront"]
}
