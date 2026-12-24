# Démo sur dev : ordre d'exécution

Outils : terraform, aws, kubectl, docker, jq, envsubst (paquet `gettext`).

0. `scripts/check.sh` (ne crée rien).
1. `cd terraform/bootstrap && terraform init && terraform apply` (export `TF_VAR_budget_email` avant).
2. `cd ../envs/shared && terraform init && terraform apply`.
3. Depuis la racine : `scripts/create.sh dev` (cluster, bases, add-ons, ArgoCD). Payant à partir d'ici.
4. Secrets Manager : remplacer les `CHANGE_ME` de `techgear/dev/{identity,catalog,order,notification}`.
5. `scripts/migrate.sh dev`
6. GitHub > Settings > Variables : `AWS_ROLE_ARN`, `AWS_TF_ROLE_ARN`, `AWS_REGION=eu-north-1`.
7. Construire les images : pousser sur `main` un commit qui touche chaque dossier de `services/`
   (le filtre de chemins ignore les services non modifiés).
8. `kubectl get ingress -A` : noter le DNS de l'ALB, le mettre dans `CORS_ORIGIN`, `FRONTEND_URL`, `API_URL`
   (Secrets Manager) et dans `API_URL_SSR` (k8s/helm/values/dev/storefront.yaml).
9. `kubectl rollout restart deployment -n <service>`.
10. **Fin de session : `scripts/destroy.sh dev`.**

## Limites connues
- HTTP seulement (pas de domaine ni de certificat).
- Une seule base PostgreSQL partagée entre les services.
- SNS/SQS et S3 non créés : le code utilise BullMQ (Redis) et Supabase.
- Grafana managé à créer à la main en `eu-west-1`.
