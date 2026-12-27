# TechGear: cloud-native e-commerce on AWS

[![Services CI/CD](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/service-ci.yml/badge.svg)](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/service-ci.yml)
[![Security Scan](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/security-scan.yml/badge.svg)](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/security-scan.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Hi! TechGear is my online store for tech gear.

It started as a single NestJS app. I wanted to learn what it takes to run something like this in the cloud, so I split it into services and moved it to Amazon EKS, with Terraform for the infrastructure, GitHub Actions to build it and Argo CD to deploy it.

**Status:** version 1 is complete. It did not work on the first try, and [what broke](#things-that-broke) is probably the most useful part of this page.

![TechGear AWS architecture](docs/images/architecture.svg)

## Links

- [Source code](https://github.com/AbdelKarim-Ensi/E-Commerce) and [pipelines](https://github.com/AbdelKarim-Ensi/E-Commerce/actions)
- Live demo of the earlier monolith: [front end](https://techgear-frontend.vercel.app) (Vercel) and [API](https://techgear-backend-ekrc.onrender.com) (Render)

The AWS environment has no permanent link: a cluster costs money every hour, so I create it when I need it and destroy it afterwards.

## Features

As a customer you can browse and search the catalogue, read reviews, keep a wishlist, fill a cart, pay with Stripe and follow your orders. You can sign in with email or with Google. As an admin you manage products, categories, orders, users and reviews from a back-office with a dashboard.

## Services

| Service | What it does |
|---|---|
| `storefront` | Angular 21 with server-side rendering |
| `identity` | Authentication, users, addresses |
| `catalog` | Products, categories, reviews, wishlist |
| `order` | Orders, coupons, payments, admin dashboard |
| `notification` | Sends emails from a BullMQ queue |

**Stack:** NestJS, Prisma, PostgreSQL, Redis, Angular, Tailwind CSS, Terraform, EKS, Karpenter, ECR, Secrets Manager, Docker, Helm, Argo CD, Trivy. External services: Stripe, Firebase, Supabase Storage, Brevo, Sentry.

## CI/CD

1. A push to `main` builds only the services that changed.
2. GitHub logs in to AWS with OIDC, so no AWS key is stored.
3. The image goes to ECR and is scanned with Trivy. A fixable critical vulnerability stops the release.
4. The new tag is committed to the `dev` Helm values, and Argo CD deploys it.

## Repository layout

```
services/       the five services
database/       Prisma schema, migrations, seed
terraform/      bootstrap, modules, environments
k8s/            Helm chart, values, Karpenter manifests
argocd/         project and ApplicationSets
scripts/        create, migrate, seed, destroy
observability/  OpenTelemetry collector configuration
backend/        earlier monolith, still used by the Render demo
```

## Run locally

You need Docker with Compose, and OpenSSL.

```bash
git clone https://github.com/AbdelKarim-Ensi/E-Commerce.git
cd E-Commerce

mkdir -p secrets   # JWT keys, not versioned
openssl genrsa -out secrets/jwt-private.pem 2048
openssl rsa -in secrets/jwt-private.pem -pubout -out secrets/jwt-public.pem
chmod 644 secrets/*.pem   # local development only
```

Create `services/{identity,catalog,order,notification}/.env.docker`, using `services/notification/.env.example` and `backend/.env.example` as references. Then run `docker compose up --build` and open `https://localhost`.

## Deploy to AWS

> **This costs real money** from `create.sh` until `destroy.sh` has finished.

You need `terraform`, `aws`, `kubectl`, `docker`, `jq`, `envsubst` and `python3`. The account ID, repository name and state bucket in this repository are mine: change them in a fork.

Once per account:

```bash
export TF_VAR_budget_email='you@example.com'
terraform -chdir=terraform/bootstrap init
terraform -chdir=terraform/bootstrap apply
```

Then set the GitHub variables `AWS_ROLE_ARN`, `AWS_TF_ROLE_ARN` and `AWS_REGION`.

Each session:

```bash
scripts/create.sh dev
# if ECR is empty, run Services CI/CD after a change in each service folder
scripts/push-secrets.sh dev
scripts/migrate.sh dev
kubectl get ingress -A                      # note the load balancer DNS name
ALB_URL=http://<alb-dns> scripts/push-secrets.sh dev
for s in identity catalog order notification; do
  kubectl -n $s delete secret $s-env --ignore-not-found
  kubectl -n $s delete pods --all
done
scripts/seed.sh                             # replaces the catalogue with demo data
scripts/destroy.sh dev                      # when you are done
```

## Things that broke

- **GitHub could not log in to AWS.** Newer repositories put owner and repository IDs in the OIDC subject. The trust policy had to match.
- **Trivy could not pull my image.** The CI role was missing `ecr:GetDownloadUrlForLayer`.
- **A build ran for over 13 minutes.** `arm64` was emulated. I moved to `amd64` only, in CI and in Karpenter.
- **A vulnerability I didn't install.** It came from the `npm` inside the base image, so I removed `npm` from the final images.
- **`identity` kept crashing.** Two Supabase variables were missing, and the old Kubernetes Secret kept the old keys.
- **Login worked, then forgot me.** Browsers reject `SameSite=None` cookies without `Secure`. Over HTTP I use `Lax`.

## Roadmap

Not built yet:

- HTTPS with a domain and certificate. Until then, never use real passwords or payment data.
- One database per service and SQS for order events.
- Observability: the Terraform and collector code exist but have not run on a cluster.
- Unit tests for `identity` and `order`.
- Redis with `noeviction`, and a narrower IAM role for Terraform.

## License

The code is released under the [MIT License](LICENSE). Third-party libraries, services, names and logos remain under their own licenses and terms. Parts of the infrastructure were adapted from DevOps course material.

## Author

**Abdel Karim Doudey**, student at ENSI · [GitHub](https://github.com/AbdelKarim-Ensi)
