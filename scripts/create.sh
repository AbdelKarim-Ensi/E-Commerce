#!/usr/bin/env bash
# Usage : scripts/create.sh <dev|staging|prod>
# Même logique que create-cluster-with-karpenter.sh du cours, avec un env en paramètre.
set -euo pipefail
ENV="${1:?usage: create.sh <dev|staging|prod>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "== STEP 1 : ECR partagé"
terraform -chdir="$ROOT/terraform/envs/shared" init
terraform -chdir="$ROOT/terraform/envs/shared" apply -auto-approve

echo "== STEP 2 : infrastructure $ENV (vpc, eks, addons, karpenter, dataplane, observability, argocd)"
terraform -chdir="$ROOT/terraform/envs/$ENV" init
terraform -chdir="$ROOT/terraform/envs/$ENV" apply -auto-approve

echo "== STEP 3 : kubeconfig"
CLUSTER="$(terraform -chdir="$ROOT/terraform/envs/$ENV" output -raw cluster_name)"
aws eks update-kubeconfig --name "$CLUSTER"

echo "== STEP 4 : manifests Karpenter"
"$ROOT/scripts/apply-manifests.sh" "$ENV"

echo "== STEP 5 : ArgoCD (projet + ApplicationSet)"
kubectl apply -f "$ROOT/argocd/project.yaml"
kubectl apply -f "$ROOT/argocd/applicationset-$ENV.yaml"

# AJOUT
echo "== STEP 6 : collecteur ADOT (si l'observabilité est activée)"
AMP_REMOTE_WRITE_URL="$(terraform -chdir="$ROOT/terraform/envs/$ENV" output -raw amp_remote_write_url 2>/dev/null || true)"
if [[ "$AMP_REMOTE_WRITE_URL" == https://* ]]; then
  export AMP_REMOTE_WRITE_URL
  export AWS_REGION="${AWS_REGION:-eu-north-1}"
  envsubst '${AWS_REGION} ${AMP_REMOTE_WRITE_URL}' < "$ROOT/observability/adot/collector.yaml" | kubectl apply -f -
fi
