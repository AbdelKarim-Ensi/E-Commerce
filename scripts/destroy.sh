#!/usr/bin/env bash
# Usage : scripts/destroy.sh <dev|staging|prod>
set -euo pipefail
ENV="${1:?usage: destroy.sh <dev|staging|prod>}"
case "$ENV" in dev|staging|prod) ;; *) echo "env inconnu : $ENV"; exit 1 ;; esac
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REGION="eu-north-1"
CLUSTER="techgear-$ENV"

wait_gone() {  # attend qu'il ne reste plus aucun objet du type donné (10 min max)
  local out
  for _ in $(seq 60); do
    out="$(kubectl get "$@" -o name)"
    [ -z "$out" ] && return 0
    sleep 10
  done
  echo "Toujours présents, arrêt : $out"; return 1
}

found="$(aws eks list-clusters --region "$REGION" --query "contains(clusters, '$CLUSTER')" --output text)"
if [ "$found" = "True" ]; then
  export KUBECONFIG="$(mktemp)"
  trap 'rm -f "$KUBECONFIG"' EXIT
  aws eks update-kubeconfig --region "$REGION" --name "$CLUSTER"

  echo "== STEP 1 : applications ArgoCD et Ingress (ALB)"
  kubectl delete -f "$ROOT/argocd/applicationset-$ENV.yaml" --ignore-not-found
  wait_gone ingress -A

  echo "== STEP 2 : nœuds Karpenter"
  kubectl delete nodepool --all
  wait_gone nodeclaims
  kubectl delete ec2nodeclass --all
else
  echo "Cluster $CLUSTER absent : passage direct à Terraform."
fi

echo "== STEP 3 : Terraform $ENV"
terraform -chdir="$ROOT/terraform/envs/$ENV" destroy
