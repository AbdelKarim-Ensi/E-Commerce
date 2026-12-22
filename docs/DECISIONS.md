# Décisions à valider

- [ ] 1. Région AWS (eu-west-1 ou eu-central-1 ; vérifier AMP et AMG ; Paris ou Milan sont plus proches de Tunis)
- [ ] 2. Comptes AWS (un pour démarrer, trois à terme)
- [ ] 3. Bus d'événements (SNS + SQS avec DLQ, ou BullMQ sur Redis)
- [ ] 4. Bases de données (une instance RDS par env, une base logique par service)
- [ ] 5. Authentification entre services (JWT RS256)
- [ ] 6. Entrée API (ALB avec routage par chemin)
- [ ] 7. Charts Helm (un chart commun : retenu)
- [ ] 8. Stockage et email (S3 + CloudFront, Brevo)
- [ ] 9. Module `admin` : répartir ses routes entre les services, ou service `admin` dédié
- [ ] 10. Liens entre domaines (Order vers User/Product, Review vers User/Product) : identifiant seul ou copie des champs

## Propriété des modèles Prisma (proposition)

| Service | Modèles |
| --- | --- |
| identity | User, RefreshToken, Address, WishlistItem |
| catalog | Product, Category, Review |
| order | Order, OrderItem, Coupon |
| payment | ProcessedWebhookEvent |
| notification | NewsletterSubscriber |

<!-- AJOUT -->
**Décision 1 (2026-12-22) :** région `eu-north-1` (Stockholm). Amazon Managed Grafana n’y est pas disponible : workspace à prévoir en `eu-west-1`.
