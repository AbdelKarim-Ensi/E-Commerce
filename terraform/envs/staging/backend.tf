terraform {
  backend "s3" {
    #     bucket         = "REPLACE-with-bootstrap-output"
    bucket = "techgear-tfstate-abdelkarim-ensi-eu-north-1"
    key    = "staging/terraform.tfstate"
    #     region         = "REPLACE-region"
    region       = "eu-north-1"
    use_lockfile = true
    encrypt      = true
  }
}
