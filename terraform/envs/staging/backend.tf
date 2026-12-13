terraform {
  backend "s3" {
    bucket         = "REPLACE-with-bootstrap-output"
    key            = "staging/terraform.tfstate"
    region         = "REPLACE-region"
    dynamodb_table = "techgear-tfstate-lock"
    encrypt        = true
  }
}
