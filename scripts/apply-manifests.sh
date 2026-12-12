#!/usr/bin/env bash
# Usage : scripts/apply-manifests.sh <env>
# Rend les YAML de k8s/manifest avec envsubst puis les applique.
set -euo pipefail
ENV="${1:?usage: apply-manifests.sh <env>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TF="$ROOT/terraform/envs/$ENV"

export CLUSTER_NAME="${CLUSTER_NAME:-$(terraform -chdir="$TF" output -raw cluster_name)}"
export NODE_ROLE_NAME="${NODE_ROLE_NAME:-$(terraform -chdir="$TF" output -raw karpenter_node_role_name)}"
export AZS="${AZS:-$(aws ec2 describe-availability-zones --query 'AvailabilityZones[:3].ZoneName' --output json | tr -d ' \n')}"
export CPU_LIMIT="${CPU_LIMIT:-50}"

for f in "$ROOT"/k8s/manifest/*.yaml; do
  envsubst < "$f" | kubectl apply -f -
done
