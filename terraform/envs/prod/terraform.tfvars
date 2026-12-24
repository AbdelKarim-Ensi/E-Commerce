# Seules valeurs qui changent entre environnements.
# region                   = "eu-west-1" # décision à valider
region                   = "eu-north-1" # AJOUT : région du compte
environment              = "prod"
vpc_cidr                 = "10.30.0.0/16"
single_nat_gateway       = false
karpenter_capacity_types = ["on-demand", "spot"]
enable_karpenter         = false
enable_observability     = false

tags = {
  Owner = "AbdelKarim-Ensi"
}

# AJOUT
kubernetes_version = "1.36"
