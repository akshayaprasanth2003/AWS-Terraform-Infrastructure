# 7.1 Create S3 Origin Access Control
resource "aws_cloudfront_origin_access_control" "s3_oac" {
  name                              = "${var.project_name}-s3-oac"
  description                       = "OAC for part images bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# 7.2 Create CloudFront distributions
resource "aws_cloudfront_distribution" "client" {
  for_each = var.client_hostnames

  enabled         = true
  is_ipv6_enabled = true
  comment         = "${var.project_name}-${each.key}"
  aliases         = each.value.aliases

  # Internal ALB origin
  origin {
    domain_name = var.origin_fqdn
    origin_id   = "internal-alb-origin"

    vpc_origin_config {
      vpc_origin_id = aws_cloudfront_vpc_origin.alb_origin.id
    }

    custom_header {
      name  = "X-Origin-Verify"
      value = var.origin_verify_secret
    }
  }

  # S3 images origin
  origin {
    domain_name              = var.part_images_bucket_domain
    origin_id                = "part-images-s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3_oac.id

    s3_origin_config {
      origin_access_identity = ""
    }
  }

  # Default application traffic to ALB
  default_cache_behavior {
    target_origin_id       = "internal-alb-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = [
      "DELETE",
      "GET",
      "HEAD",
      "OPTIONS",
      "PATCH",
      "POST",
      "PUT"
    ]

    cached_methods = [
      "GET",
      "HEAD"
    ]

    # Forward viewer headers, including Host, to ALB
    cache_policy_id = "413f5d5d-6b6c-4a1b-bb9a-1e6b6e2b8a3d"

    origin_request_policy_id = "216adef6-5c7f-47e4-b989-5492eafa07d3"

    compress = true
  }

  # Part images served from S3
  ordered_cache_behavior {
    path_pattern           = "/images/*"
    target_origin_id       = "part-images-s3-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods = ["GET", "HEAD"]
    cached_methods  = ["GET", "HEAD"]

    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"

    compress = true
  }

  # ACM certificate from us-east-1
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate_validation.cloudfront_cert.certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  # Attach CloudFront WAF
  web_acl_id = aws_wafv2_web_acl.cloudfront_waf.arn

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  price_class = "PriceClass_All"

  tags = {
    Environment = "Production"
    Project     = var.project_name
    ManagedBy   = "Terraform"
  }

  wait_for_deployment = true
}

# 11. S3 bucket policy - Allow CloudFront OAC access
data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "part_images_policy" {
  statement {
    sid    = "AllowCloudFrontOACRead"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = [
      "s3:GetObject"
    ]

    resources = [
      "arn:aws:s3:::${var.part_images_bucket_id}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceAccount"

      values = [
        data.aws_caller_identity.current.account_id
      ]
    }

    condition {
      test     = "ArnLike"
      variable = "AWS:SourceArn"

      values = [
        "arn:aws:cloudfront::${data.aws_caller_identity.current.account_id}:distribution/*"
      ]
    }
  }
}

resource "aws_s3_bucket_policy" "part_images_policy" {
  bucket = var.part_images_bucket_id
  policy = data.aws_iam_policy_document.part_images_policy.json
}
