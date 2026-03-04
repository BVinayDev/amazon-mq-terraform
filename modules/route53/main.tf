data "aws_route53_zone" "main" {
  name         = var.route53_zone_name
  private_zone = false
}

resource "aws_route53_health_check" "mq" {
  fqdn              = var.mq_endpoint
  port              = 443
  type              = "HTTPS"
  resource_path     = "/api/health"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "${var.name_prefix}-mq-health-check"
  }
}

resource "aws_route53_record" "primary" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = "mq.${var.route53_zone_name}"
  type    = "CNAME"
  ttl     = 60

  weighted_routing_policy {
    weight = 100
  }

  set_identifier = "${var.name_prefix}-primary"
  records        = [var.mq_endpoint]
  health_check_id = aws_route53_health_check.mq.id
}
