#!/usr/bin/env bash
# AJOUT : vérifie tout le Terraform sans rien créer sur AWS.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
terraform -chdir="$ROOT/terraform" fmt -check -recursive
for d in bootstrap envs/shared envs/dev envs/staging envs/prod; do
  echo "== $d"
  # Dossier de travail temporaire : ne touche pas à l'état déjà initialisé.
  TMP="$(mktemp -d)"
  TF_DATA_DIR="$TMP" terraform -chdir="$ROOT/terraform/$d" init -backend=false -input=false >/dev/null
  TF_DATA_DIR="$TMP" terraform -chdir="$ROOT/terraform/$d" validate
  rm -rf "$TMP"
done
