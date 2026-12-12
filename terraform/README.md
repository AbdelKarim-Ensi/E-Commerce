# terraform/

```
bootstrap/   # à lancer une fois : bucket d'état, verrou DynamoDB, OIDC GitHub
modules/     # briques réutilisables, aucune valeur propre à un env
envs/        # une configuration par env : mêmes modules, tfvars différents
```

## Utilisation
1. `cd bootstrap && terraform init && terraform apply` (état local).
2. Reporter le nom du bucket dans `envs/*/backend.tf`.
3. `cd envs/shared && terraform init && terraform apply` (ECR).
4. `cd envs/dev && terraform init && terraform plan`.

## Plan d'adressage (modules/vpc)

| Env | VPC | Publics (/24) | Privés EKS (/20) | Données (/24) |
| --- | --- | --- | --- | --- |
| dev | 10.10.0.0/16 | .0 .1 .2 | .16 .32 .48 | .100 .101 .102 |
| staging | 10.20.0.0/16 | idem | idem | idem |
| prod | 10.30.0.0/16 | idem | idem | idem |

NAT Gateway : une seule en dev et staging, une par zone en prod.
