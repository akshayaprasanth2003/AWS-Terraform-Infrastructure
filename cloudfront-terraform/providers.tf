terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0"
    }
  }
}

# Primary region: Ohio
provider "aws" {
  region = "us-east-2"
}

# CloudFront certificate and WAF region: Virginia
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}
