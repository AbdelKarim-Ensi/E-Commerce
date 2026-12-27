# TechGear: cloud-native e-commerce on AWS

[![Services CI/CD](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/service-ci.yml/badge.svg)](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/service-ci.yml)
[![Security Scan](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/security-scan.yml/badge.svg)](https://github.com/AbdelKarim-Ensi/E-Commerce/actions/workflows/security-scan.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Hi! TechGear is my online store for tech gear.

It started as a single NestJS app. I wanted to learn what it takes to run something like this in the cloud, so I split it into services and moved it to Amazon EKS, with Terraform for the infrastructure, GitHub Actions to build it and Argo CD to deploy it.

**Status:** version 1 is complete.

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

## License

The code is released under the [MIT License](LICENSE). Third-party libraries, services, names and logos remain under their own licenses and terms. Parts of the infrastructure were adapted from DevOps course material.

## Author

**Abdel Karim Doudey**, student at ENSI · [GitHub](https://github.com/AbdelKarim-Ensi)
