terraform {
  backend "s3" {
    bucket       = "weblink-terraform-statefile01"
    key          = "terraform/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
