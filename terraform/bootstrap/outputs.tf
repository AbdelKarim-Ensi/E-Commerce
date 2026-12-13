output "tfstate_bucket" {
  value = aws_s3_bucket.tfstate.bucket
}

output "tfstate_lock_table" {
  value = aws_dynamodb_table.lock.name
}

output "github_ci_role_arn" {
  value = aws_iam_role.github_ci.arn
}
