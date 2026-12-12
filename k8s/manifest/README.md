# k8s/manifest

YAML Karpenter appliqués **après** `terraform apply` du module karpenter.
Source : cours `17_Autoscaling_Karpenter/17_01_Karpenter_Install/04_KARPENTER_k8s-manifests`.

Les valeurs en dur du cours sont remplacées par des variables, rendues par `envsubst` :

```
export CLUSTER_NAME=techgear-dev
export NODE_ROLE_NAME=techgear-dev-karpenter-node-role   # sortie du module karpenter
export AZS='["eu-west-1a","eu-west-1b","eu-west-1c"]'
export CAPACITY_ON_DEMAND_CPU_LIMIT=50
scripts/apply-manifests.sh dev
```
