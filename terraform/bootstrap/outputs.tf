output "tfstate_bucket" {
  value = aws_s3_bucket.tfstate.bucket
}


output "github_ci_role_arn" {
  value = aws_iam_role.github_ci.arn
}
