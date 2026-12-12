#!/usr/bin/env bash
# Usage : scripts/destroy.sh <dev|staging|prod>
# Supprime d'abord ce qui crée des ressources AWS depuis Kubernetes (ALB, nœuds Karpenter), puis Terraform.
set -euo pipefail
ENV="${1:?usage: destroy.sh <dev|staging|prod>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "== STEP 1 : ArgoCD applications (supprime les Ingress, donc les ALB)"
kubectl delete -f "$ROOT/argocd/applicationset-$ENV.yaml" --ignore-not-found
echo "Attente de la suppression des ALB..." && sleep 60

echo "== STEP 2 : NodePools Karpenter (supprime les nœuds EC2)"
kubectl delete nodepool --all --ignore-not-found
kubectl delete ec2nodeclass --all --ignore-not-found

echo "== STEP 3 : infrastructure $ENV"
terraform -chdir="$ROOT/terraform/envs/$ENV" destroy -auto-approve
# Le dossier shared (ECR) n'est pas détruit ici : il sert à tous les envs.
