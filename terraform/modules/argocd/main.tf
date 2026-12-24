# TODO : porter depuis Udemy-Course/21_DevOps_CICD/21_02_CD_ArgoCD_Install
# AJOUT : porté depuis 21_02 (installation Helm d'ArgoCD)
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  namespace        = "argocd"
  create_namespace = true
  timeout          = 600
}
