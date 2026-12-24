resource "aws_acm_certificate" "cloudfront_cert" {
  provider = aws.us_east_1

  domain_name = var.acm_domain_name

  subject_alternative_names = var.acm_subject_alternative_names

  validation_method = "DNS"

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name        = "${var.project_name}-cloudfront-cert"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

resource "aws_acm_certificate_validation" "cloudfront_cert" {
  provider = aws.us_east_1

  certificate_arn = aws_acm_certificate.cloudfront_cert.arn

  validation_record_fqdns = var.acm_validation_record_fqdns
}

output "acm_certificate_arn" {
  value = aws_acm_certificate.cloudfront_cert.arn
}
