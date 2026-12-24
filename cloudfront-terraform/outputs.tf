output "cloudfront_distribution_ids" {
  description = "CloudFront distribution IDs"

  value = {
    for name, distribution in aws_cloudfront_distribution.client :
    name => distribution.id
  }
}

output "cloudfront_distribution_domains" {
  description = "CloudFront distribution domain names"

  value = {
    for name, distribution in aws_cloudfront_distribution.client :
    name => distribution.domain_name
  }
}

output "cloudfront_vpc_origin_id" {
  value = aws_cloudfront_vpc_origin.alb_origin.id
}
