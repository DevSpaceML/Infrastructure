output "alb_dns_name" {
  description = "DNS name for dev ALB"
  value = aws_lb.dev_alb.dns_name
}

output "alb_arn" {
  description = "arn of alb"
  value = aws_lb.dev_alb.arn
}

output "aws_lb_listener_arn" {
  description = "arn of https listener"
  value = aws_lb_listener.https.arn
}
