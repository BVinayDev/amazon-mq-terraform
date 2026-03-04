output "dns_record" {
  value = "mq.${var.route53_zone_name}"
}

output "health_check_id" {
  value = aws_route53_health_check.mq.id
}
