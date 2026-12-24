terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_vpc" "weblink_prod" {
}
# Existing S3 Bucket
resource "aws_s3_bucket" "weblink_s3" {
  bucket = "amazon-akshay-s3-bucket"

  tags = {
    Name        = "amazon-akshay-s3-bucket"
    Environment = "Production"
    Project     = "WebLink"
    ManagedBy   = "Terraform"
  }
}

resource "aws_s3_bucket_versioning" "weblink_s3_versioning" {
  bucket = aws_s3_bucket.weblink_s3.id
  versioning_configuration {
    status = "Disabled"
  }
}

resource "aws_iam_user" "user1" {
  name = "Akshay03"
}
