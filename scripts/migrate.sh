#!/usr/bin/env bash
# AJOUT : applique les migrations Prisma depuis le cluster (RDS est privée).
# Usage : scripts/migrate.sh <dev|staging|prod>
set -euo pipefail
ENV="${1:?usage: migrate.sh <env>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
REGION="${AWS_REGION:-eu-north-1}"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="$ACCOUNT.dkr.ecr.$REGION.amazonaws.com"
IMAGE="$REGISTRY/techgear/migrations:$(git -C "$ROOT" rev-parse HEAD)"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
# Tags immuables : on ne repousse pas une image déjà présente.
if ! aws ecr describe-images --region "$REGION" --repository-name techgear/migrations \
     --image-ids imageTag="${IMAGE##*:}" >/dev/null 2>&1; then
  docker build --platform linux/amd64 -t "$IMAGE" "$ROOT/database"
  docker push "$IMAGE"
fi

DATABASE_URL="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id "techgear/$ENV/identity" \
  --query SecretString --output text | jq -r .DATABASE_URL)"

kubectl create namespace migrations --dry-run=client -o yaml | kubectl apply -f -
printf '%s' "$DATABASE_URL" | kubectl -n migrations create secret generic db \
  --from-file=DATABASE_URL=/dev/stdin --dry-run=client -o yaml | kubectl apply -f -

kubectl -n migrations delete job db-migrate --ignore-not-found
kubectl apply -f - <<YAML
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migrate
  namespace: migrations
spec:
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
        - name: migrate
          image: $IMAGE
          envFrom:
            - secretRef:
                name: db
YAML
kubectl -n migrations wait --for=condition=complete job/db-migrate --timeout=300s
kubectl -n migrations logs job/db-migrate
