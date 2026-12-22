# Seules valeurs qui changent entre environnements.
# region                   = "eu-west-1" # décision à valider
region                   = "eu-north-1" # AJOUT : région du compte
environment              = "dev"
vpc_cidr                 = "10.10.0.0/16"
single_nat_gateway       = true
karpenter_capacity_types = ["spot"]
enable_karpenter         = true
enable_observability     = false

tags = {
  Owner = "AbdelKarim-Ensi"
}

# AJOUT : le cours utilise 1.34, passé en support étendu le 2026-12-02
kubernetes_version = "1.36"
