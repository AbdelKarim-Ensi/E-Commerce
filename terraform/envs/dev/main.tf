data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  azs          = slice(data.aws_availability_zones.available.names, 0, 3)
  cluster_name = "${var.project}-${var.environment}"
}

module "vpc" {
  source = "../../modules/vpc"

  name               = var.environment
  cluster_name       = local.cluster_name
  vpc_cidr           = var.vpc_cidr
  azs                = local.azs
  single_nat_gateway = var.single_nat_gateway
  tags               = var.tags
}

# Phases suivantes : décommenter au fur et à mesure du portage.
#
# module "eks" {
#   source             = "../../modules/eks"
#   cluster_name       = local.cluster_name
#   kubernetes_version = var.kubernetes_version
#   vpc_id             = module.vpc.vpc_id
#   private_subnet_ids = module.vpc.private_subnet_ids
# }
#
# module "addons" {
#   source       = "../../modules/addons"
#   cluster_name = module.eks.cluster_name
#   domain_name  = "REPLACE-domain"
# }
#
# module "karpenter" {
#   count        = var.enable_karpenter ? 1 : 0
#   source       = "../../modules/karpenter"
#   cluster_name = module.eks.cluster_name
# }
#
# module "dataplane" {
#   source          = "../../modules/dataplane"
#   name            = var.environment
#   vpc_id          = module.vpc.vpc_id
#   data_subnet_ids = module.vpc.data_subnet_ids
#   services        = ["identity", "catalog", "order", "notification"]
# }
#
# module "observability" {
#   count        = var.enable_observability ? 1 : 0
#   source       = "../../modules/observability"
#   cluster_name = module.eks.cluster_name
# }
#
# module "argocd" {
#   source          = "../../modules/argocd"
#   cluster_name    = module.eks.cluster_name
#   gitops_repo_url = "https://github.com/AbdelKarim-Ensi/E-Commerce.git"
# }

# AJOUT : module EKS activé (le bloc commenté plus haut reste pour référence)
module "eks" {
  source             = "../../modules/eks"
  cluster_name       = local.cluster_name
  kubernetes_version = var.kubernetes_version
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids

  # La NAT doit exister avant que les nœuds démarrent.
  depends_on = [module.vpc]
}

# AJOUT : modules de la phase 2 (les blocs commentés plus haut restent pour référence)
module "addons" {
  source             = "../../modules/addons"
  cluster_name       = module.eks.cluster_name
  vpc_id             = module.vpc.vpc_id
  region             = var.region
  domain_name        = var.domain_name
  enable_externaldns = var.domain_name != ""

  depends_on = [module.eks]
}

module "karpenter" {
  count            = var.enable_karpenter ? 1 : 0
  source           = "../../modules/karpenter"
  cluster_name     = module.eks.cluster_name
  cluster_endpoint = module.eks.cluster_endpoint

  depends_on = [module.addons]
}

module "dataplane" {
  source                   = "../../modules/dataplane"
  name                     = var.environment
  cluster_name             = module.eks.cluster_name
  vpc_id                   = module.vpc.vpc_id
  data_subnet_ids          = module.vpc.data_subnet_ids
  client_security_group_id = module.eks.cluster_security_group_id
  services                 = ["identity", "catalog", "order", "notification"]
  multi_az                 = var.environment == "prod"
}

module "observability" {
  count        = var.enable_observability ? 1 : 0
  source       = "../../modules/observability"
  cluster_name = module.eks.cluster_name

  depends_on = [module.addons]
}

module "argocd" {
  source          = "../../modules/argocd"
  cluster_name    = module.eks.cluster_name
  gitops_repo_url = "https://github.com/AbdelKarim-Ensi/E-Commerce.git"

  depends_on = [module.addons]
}
