# AJOUT : rôle séparé pour terraform.yml (jobs avec "environment:")
data "aws_iam_policy_document" "github_terraform_assume" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values = [
        for pair in setproduct(var.github_repos, ["shared", "dev", "staging", "prod"]) :
        "repo:${pair[0]}:environment:${pair[1]}"
      ]
    }
  }
}

resource "aws_iam_role" "github_terraform" {
  name               = "${var.project}-github-terraform"
  assume_role_policy = data.aws_iam_policy_document.github_terraform_assume.json
}

# Large : Terraform crée de l'IAM. Protéger les environnements GitHub (approbation, branche main).
resource "aws_iam_role_policy_attachment" "github_terraform" {
  role       = aws_iam_role.github_terraform.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

output "github_terraform_role_arn" {
  value = aws_iam_role.github_terraform.arn
}
