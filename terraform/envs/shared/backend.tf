terraform {
  backend "s3" {
    bucket         = "REPLACE-with-bootstrap-output"
    key            = "shared/terraform.tfstate"
    region         = "REPLACE-region"
    dynamodb_table = "techgear-tfstate-lock"
    encrypt        = true
  }
}
