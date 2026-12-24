# TODO : porter depuis Udemy-Course/20_Observability_OpenTelemetry
# AJOUT : porté depuis le cours 20 (05_OPENTELEMTRY) : ADOT, AMP, rôles
data "aws_iam_policy_document" "pod_assume" {
  statement {
    actions = ["sts:AssumeRole", "sts:TagSession"]
    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }
  }
}

resource "aws_eks_addon" "cert_manager" {
  cluster_name = var.cluster_name
  addon_name   = "cert-manager"
}

resource "aws_eks_addon" "adot" {
  cluster_name = var.cluster_name
  addon_name   = "adot"
  depends_on   = [aws_eks_addon.cert_manager]
}

resource "aws_eks_addon" "ksm" {
  cluster_name = var.cluster_name
  addon_name   = "kube-state-metrics"
}

resource "aws_eks_addon" "node_exporter" {
  cluster_name = var.cluster_name
  addon_name   = "prometheus-node-exporter"
}

resource "aws_prometheus_workspace" "this" {
  alias = var.cluster_name
}

resource "aws_iam_role" "collector" {
  name               = "${var.cluster_name}-adot-collector"
  assume_role_policy = data.aws_iam_policy_document.pod_assume.json
}

resource "aws_iam_role_policy_attachment" "collector" {
  for_each   = toset(["AmazonPrometheusRemoteWriteAccess", "AWSXrayWriteOnlyAccess", "CloudWatchAgentServerPolicy"])
  role       = aws_iam_role.collector.name
  policy_arn = "arn:aws:iam::aws:policy/${each.key}"
}

resource "aws_eks_pod_identity_association" "collector" {
  cluster_name    = var.cluster_name
  namespace       = "observability"
  service_account = "adot-collector"
  role_arn        = aws_iam_role.collector.arn
}
