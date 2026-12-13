# k8s/helm

```
charts/techgear-service/   # un chart commun aux 6 services (Deployment, Service, HPA, PDB, Ingress ALB, ServiceAccount, SecretProviderClass)
values/{dev,staging,prod}/ # un fichier de valeurs par service
```

Inspiration : cours `12_Helm` et `19_Helm_RetailStore_AWS_Dataplane/03_RetailStore_Helm_with_Data_Plane`.

Test local du rendu :
```
helm template identity k8s/helm/charts/techgear-service -f k8s/helm/values/dev/identity.yaml
```

La CI écrit `image.tag` dans `values/dev/<service>.yaml`. Promotion vers staging et prod : pull request qui copie le tag.
