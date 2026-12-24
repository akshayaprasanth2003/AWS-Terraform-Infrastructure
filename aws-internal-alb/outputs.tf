output "internal_alb_name" {
  value = aws_lb.internal_alb.name
}

output "internal_alb_dns_name" {
  value = aws_lb.internal_alb.dns_name
}

output "internal_alb_arn" {
  value = aws_lb.internal_alb.arn
}

output "alb_https_security_group_id" {
  value = aws_security_group.alb_https_sg.id
}

output "alb_http_security_group_id" {
  value = aws_security_group.alb_http_sg.id
}

output "wl25_target_group_arn" {
  value = aws_lb_target_group.wl25_tg.arn
}

output "wl5_target_group_arn" {
  value = aws_lb_target_group.wl5_tg.arn
}

output "wl6_target_group_arn" {
  value = aws_lb_target_group.wl6_tg.arn
}
