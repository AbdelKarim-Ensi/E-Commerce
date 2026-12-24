#!/usr/bin/env bash
# AJOUT : copie les valeurs des .env.docker locaux vers AWS Secrets Manager.
# À lancer APRÈS create.sh (les secrets doivent exister). N'affiche aucune valeur.
# Usage : scripts/push-secrets.sh <env>
#         ALB_URL=http://xxx.elb.amazonaws.com scripts/push-secrets.sh <env>
set -euo pipefail
ENV="${1:?usage: push-secrets.sh <dev|staging|prod>}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export ENV ROOT REGION="${AWS_REGION:-eu-north-1}" ALB_URL="${ALB_URL:-}"

python3 - <<'PY'
import json, os, pathlib, subprocess, sys
env, root, region, alb = (os.environ[k] for k in ("ENV", "ROOT", "REGION", "ALB_URL"))
root = pathlib.Path(root)
# Ces URL valent localhost en local : on ne les copie jamais, elles viennent de ALB_URL.
URLS = {"CORS_ORIGIN", "FRONTEND_URL", "API_URL"}

def read_env(path):
    out = {}
    if path.is_file():
        for line in path.read_text().splitlines():
            line = line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            k, v = line.split("=", 1)
            v = v.strip()
            if len(v) >= 2 and v[0] == v[-1] and v[0] in "\"'":
                v = v[1:-1]
            out[k.strip().removeprefix("export ")] = v
    return out

def aws(*args, data=None):
    return subprocess.run(["aws", "--region", region, "secretsmanager", *args],
                          input=data, capture_output=True, text=True, check=True).stdout

for svc in ("identity", "catalog", "order", "notification"):
    name = f"techgear/{env}/{svc}"
    try:
        cur = json.loads(aws("get-secret-value", "--secret-id", name, "--query", "SecretString", "--output", "text"))
    except subprocess.CalledProcessError as e:
        sys.exit(f"{name} illisible : {e.stderr.strip()}")
    local = {**read_env(root / "backend/.env.docker"), **read_env(root / f"services/{svc}/.env.docker")}
    done, missing = [], []
    for key, value in cur.items():
        if key in URLS and alb:
            new = alb.rstrip("/")
        elif "CHANGE_ME" not in str(value):
            continue
        elif key not in URLS and local.get(key):
            new = local[key]
        else:
            missing.append(key)
            continue
        if new != value:
            cur[key] = new
            done.append(key)
    if done:
        aws("put-secret-value", "--secret-id", name, "--secret-string", "file:///dev/stdin", data=json.dumps(cur))
    print(f"{svc}: mis à jour {done or '-'} | encore CHANGE_ME {missing or '-'}")
PY
