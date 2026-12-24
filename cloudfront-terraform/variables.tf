variable "project_name" {
  description = "Project name"
  type        = string
  default     = "weblink"
}

variable "alb_dns_name" {
  description = "Internal ALB DNS name in us-east-2"
  type        = string
}

variable "alb_arn" {
  description = "Internal ALB ARN"
  type        = string
}

variable "origin_fqdn" {
  description = "Private DNS hostname covered by the ALB HTTPS certificate"
  type        = string
}

variable "origin_verify_secret" {
  description = "Optional secret header used to verify CloudFront origin requests"
  type        = string
  sensitive   = true
}

variable "part_images_bucket_domain" {
  description = "S3 bucket regional domain name"
  type        = string
}

variable "part_images_bucket_id" {
  description = "S3 bucket name"
  type        = string
}

variable "client_hostnames" {
  description = "Client hostname groups"
  type = map(object({
    aliases = list(string)
  }))
}

variable "existing_distributions" {
  description = "Existing CloudFront distribution IDs"
  type        = map(string)
  default     = {}
}

variable "acm_domain_name" {
  description = "Primary ACM certificate domain"
  type        = string
}

variable "acm_subject_alternative_names" {
  description = "Additional certificate hostnames"
  type        = list(string)
  default     = []
}

variable "acm_validation_record_fqdns" {
  description = "DNS validation record FQDNs created in your DNS provider"
  type        = list(string)
  default     = []
}
