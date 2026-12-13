# argocd

Source : cours `21_DevOps_CICD/21_03_CD_ArgoCD_Helm` (le cours n'a qu'une Application ; ici un ApplicationSet par env).

ArgoCD est installé dans chaque cluster (module `terraform/modules/argocd`).
Appliquer dans le cluster de l'env concerné :

```
kubectl apply -f argocd/project.yaml
kubectl apply -f argocd/applicationset-dev.yaml
```

- dev et staging : synchronisation automatique.
- prod : synchronisation manuelle (pas de `automated`).
