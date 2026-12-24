# A. Fetch existing AWS resources

# Existing VPC
data "aws_vpc" "existing" {
  id = var.vpc_id
}

# CloudFront managed prefix list
data "aws_ec2_managed_prefix_list" "cloudfront" {
  name = "com.amazonaws.global.cloudfront.origin-facing"
}

# Existing Auto Scaling Groups
data "aws_autoscaling_group" "wl25" {
  name = var.wl25_asg_name
}

data "aws_autoscaling_group" "wl5" {
  name = var.wl5_asg_name
}

data "aws_autoscaling_group" "wl6" {
  name = var.wl6_asg_name
}

# B. ALB security groups (split to stay within the 60-rule default SG quota)

# HTTPS Security Group
resource "aws_security_group" "alb_https_sg" {
  name        = "WebLink-ALB-HTTPS-SG"
  description = "Allow HTTPS traffic from CloudFront and backend egress"
  vpc_id      = data.aws_vpc.existing.id

  ingress {
    description     = "HTTPS from CloudFront"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront.id]
  }

  egress {
    description = "Backend application traffic"
    from_port   = var.application_port
    to_port     = var.application_port
    protocol    = "tcp"
    cidr_blocks = [data.aws_vpc.existing.cidr_block]
  }

  tags = {
    Name        = "WebLink-ALB-HTTPS-SG"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# HTTP Security Group
resource "aws_security_group" "alb_http_sg" {
  name        = "WebLink-ALB-HTTP-SG"
  description = "Allow HTTP traffic from CloudFront"
  vpc_id      = data.aws_vpc.existing.id

  ingress {
    description     = "HTTP from CloudFront"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    prefix_list_ids = [data.aws_ec2_managed_prefix_list.cloudfront.id]
  }

  tags = {
    Name        = "WebLink-ALB-HTTP-SG"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# C. Create internal Application Load Balancer
resource "aws_lb" "internal_alb" {
  name               = "WebLink-Internal-ALB"
  internal           = true
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb_https_sg.id,
    aws_security_group.alb_http_sg.id
  ]

  subnets = var.private_subnet_ids

  enable_deletion_protection = true

  tags = {
    Name        = "WebLink-Internal-ALB"
    Environment = "Production"
    ManagedBy   = "Terraform"
  }
}

# D. Create three target groups

# WL25 Target Group - Default
resource "aws_lb_target_group" "wl25_tg" {
  name        = "WebLink-WL25-TG"
  port        = var.application_port
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.existing.id
  target_type = "instance"

  health_check {
    enabled             = true
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "WebLink-WL25-TG"
  }
}

# WL5 Target Group
resource "aws_lb_target_group" "wl5_tg" {
  name        = "WebLink-WL5-TG"
  port        = var.application_port
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.existing.id
  target_type = "instance"

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "WebLink-WL5-TG"
  }
}

# WL6 Target Group
resource "aws_lb_target_group" "wl6_tg" {
  name        = "WebLink-WL6-TG"
  port        = var.application_port
  protocol    = "HTTP"
  vpc_id      = data.aws_vpc.existing.id
  target_type = "instance"

  health_check {
    path                = "/"
    protocol            = "HTTP"
    matcher             = "200-399"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Name = "WebLink-WL6-TG"
  }
}

# E. Attach existing Auto Scaling Groups
resource "aws_autoscaling_attachment" "wl25_attachment" {
  autoscaling_group_name = data.aws_autoscaling_group.wl25.name
  lb_target_group_arn    = aws_lb_target_group.wl25_tg.arn
}

resource "aws_autoscaling_attachment" "wl5_attachment" {
  autoscaling_group_name = data.aws_autoscaling_group.wl5.name
  lb_target_group_arn    = aws_lb_target_group.wl5_tg.arn
}

resource "aws_autoscaling_attachment" "wl6_attachment" {
  autoscaling_group_name = data.aws_autoscaling_group.wl6.name
  lb_target_group_arn    = aws_lb_target_group.wl6_tg.arn
}

# F. HTTP listener - Redirect to HTTPS
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.internal_alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}

# G. HTTPS listener - ACM certificate
resource "aws_lb_listener" "https" {
  load_balancer_arn = aws_lb.internal_alb.arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn = var.acm_certificate_arn

  # Default routing to WL25
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wl25_tg.arn
  }
}

# H. Host-header routing - WL5 and WL6

# WL5 Host Header Rule
resource "aws_lb_listener_rule" "wl5_rule" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 10

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wl5_tg.arn
  }

  condition {
    host_header {
      values = [var.wl5_hostname]
    }
  }
}

# WL6 Host Header Rule
resource "aws_lb_listener_rule" "wl6_rule" {
  listener_arn = aws_lb_listener.https.arn
  priority     = 20

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.wl6_tg.arn
  }

  condition {
    host_header {
      values = [var.wl6_hostname]
    }
  }
}
