variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "vpc_id" {
  description = "Existing VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Three existing private subnet IDs"
  type        = list(string)

  validation {
    condition     = length(var.private_subnet_ids) == 3
    error_message = "Provide exactly three private subnet IDs."
  }
}

variable "acm_certificate_arn" {
  description = "ACM certificate ARN"
  type        = string
}

variable "wl25_asg_name" {
  type        = string
  description = "Existing WL25 Auto Scaling Group name"
}

variable "wl5_asg_name" {
  type        = string
  description = "Existing WL5 Auto Scaling Group name"
}

variable "wl6_asg_name" {
  type        = string
  description = "Existing WL6 Auto Scaling Group name"
}

variable "wl5_hostname" {
  type        = string
  description = "WL5 host header"
}

variable "wl6_hostname" {
  type        = string
  description = "WL6 host header"
}

variable "application_port" {
  description = "Backend application port"
  type        = number
  default     = 80
}
