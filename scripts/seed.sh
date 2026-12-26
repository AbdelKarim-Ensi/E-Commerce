set -euo pipefail
[[ $(kubectl config current-context) == *cluster/techgear-dev ]] || { echo "Mauvais cluster"; exit 1; }
read -rp "Email admin : " ADMIN_EMAIL
read -rsp "Mot de passe admin (8 caractères min.) : " ADMIN_PASSWORD; echo

trap 'kubectl -n migrations delete pod seed --ignore-not-found; kubectl -n migrations delete secret seed-admin --ignore-not-found' EXIT
kubectl -n migrations delete pod seed --ignore-not-found
kubectl -n migrations delete secret seed-admin --ignore-not-found
printf 'ADMIN_EMAIL=%s\nADMIN_PASSWORD=%s\n' "$ADMIN_EMAIL" "$ADMIN_PASSWORD" |
  kubectl -n migrations create secret generic seed-admin --from-env-file=/dev/stdin

kubectl apply -f - <<YAML
apiVersion: v1
kind: Pod
metadata: {name: seed, namespace: migrations}
spec:
  restartPolicy: Never
  containers:
    - name: seed
      image: node:22-alpine
      command: ["sleep", "900"]
      envFrom:
        - secretRef: {name: db}
        - secretRef: {name: seed-admin}
YAML
kubectl -n migrations wait --for=condition=Ready pod/seed --timeout=120s
tar -C database -cf - package.json package-lock.json prisma |
  kubectl -n migrations exec -i seed -- sh -c 'mkdir /tmp/w && tar -xf - -C /tmp/w'
kubectl -n migrations exec seed -- sh -c 'cd /tmp/w && apk add --no-cache openssl && npm ci && npx prisma generate && npx tsx prisma/seed.ts'
