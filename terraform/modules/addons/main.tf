# TODO : porter depuis Udemy-Course/17_Autoscaling_Karpenter/17_01_Karpenter_Install/02_EKS_terraform-manifests_with_addons
# AJOUT : porté depuis c11 à c17 + metrics server
data "aws_iam_policy_document" "pod_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_eks_addon" "pod_identity" {
  cluster_name                = var.cluster_name
  addon_name                  = "eks-pod-identity-agent"
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "OVERWRITE"
}

# --- AWS Load Balancer Controller (c14) ---
data "http" "lbc_policy" {
  url = "https://raw.githubusercontent.com/kubernetes-sigs/aws-load-balancer-controller/${var.lbc_policy_ref}/docs/install/iam_policy.json"
}

resource "aws_iam_policy" "lbc" {
  name   = "${var.cluster_name}-lbc"
  policy = data.http.lbc_policy.response_body
}

resource "aws_iam_role" "lbc" {
  name               = "${var.cluster_name}-lbc"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}

resource "aws_iam_role_policy_attachment" "lbc" {
  role       = aws_iam_role.lbc.name
  policy_arn = aws_iam_policy.lbc.arn
}

resource "aws_eks_pod_identity_association" "lbc" {
  cluster_name    = var.cluster_name
  namespace       = "kube-system"
  service_account = "aws-load-balancer-controller"
  role_arn        = aws_iam_role.lbc.arn
}

resource "helm_release" "lbc" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  timeout    = 600
  set = [
    { name = "serviceAccount.name", value = "aws-load-balancer-controller" },
    { name = "clusterName", value = var.cluster_name },
    { name = "vpcId", value = var.vpc_id },
    { name = "region", value = var.region },
  ]
  depends_on = [aws_eks_addon.pod_identity, aws_eks_pod_identity_association.lbc, aws_iam_role_policy_attachment.lbc]
}

# --- EBS CSI (c15) ---
resource "aws_iam_role" "ebs" {
  name               = "${var.cluster_name}-ebs-csi"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}

resource "aws_iam_role_policy_attachment" "ebs" {
  role       = aws_iam_role.ebs.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy"
}

resource "aws_eks_addon" "ebs" {
  cluster_name = var.cluster_name
  addon_name   = "aws-ebs-csi-driver"
  pod_identity_association {
    service_account = "ebs-csi-controller-sa"
    role_arn        = aws_iam_role.ebs.arn
  }
  depends_on = [aws_eks_addon.pod_identity, aws_iam_role_policy_attachment.ebs]
}

# --- Secrets Store CSI + provider AWS (c16) ---
resource "helm_release" "secrets_csi" {
  name       = "csi-secrets-store"
  repository = "https://kubernetes-sigs.github.io/secrets-store-csi-driver/charts"
  chart      = "secrets-store-csi-driver"
  namespace  = "kube-system"
  timeout    = 600
  set = [
    { name = "syncSecret.enabled", value = "true" },
    { name = "tokenRequests[0].audience", value = "pods.eks.amazonaws.com" },
  ]
  depends_on = [aws_eks_addon.pod_identity, helm_release.lbc]
}

resource "helm_release" "secrets_aws" {
  name       = "secrets-provider-aws"
  repository = "https://aws.github.io/secrets-store-csi-driver-provider-aws"
  chart      = "secrets-store-csi-driver-provider-aws"
  namespace  = "kube-system"
  timeout    = 600
  set = [
    { name = "secrets-store-csi-driver.install", value = "false" },
    { name = "tolerations[0].operator", value = "Exists" },
  ]
  depends_on = [helm_release.secrets_csi]
}

resource "aws_eks_addon" "metrics_server" {
  cluster_name = var.cluster_name
  addon_name   = "metrics-server"
}

# --- ExternalDNS (c17), seulement avec un domaine ---
resource "aws_iam_role" "dns" {
  count              = var.enable_externaldns ? 1 : 0
  name               = "${var.cluster_name}-external-dns"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}

resource "aws_iam_role_policy_attachment" "dns" {
  count      = var.enable_externaldns ? 1 : 0
  role       = aws_iam_role.dns[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonRoute53FullAccess"
}

resource "aws_eks_addon" "dns" {
  count        = var.enable_externaldns ? 1 : 0
  cluster_name = var.cluster_name
  addon_name   = "external-dns"
  pod_identity_association {
    service_account = "external-dns"
    role_arn        = aws_iam_role.dns[0].arn
  }
  depends_on = [aws_eks_addon.pod_identity]
}
