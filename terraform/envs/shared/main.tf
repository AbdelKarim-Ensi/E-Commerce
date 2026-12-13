module "ecr" {
  source = "../../modules/ecr"

  repositories = ["identity", "catalog", "order", "payment", "notification", "storefront"]
}
