output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "mq_broker_id" {
  description = "Amazon MQ broker ID"
  value       = module.amazon_mq.mq_broker_id
}

output "mq_endpoint" {
  description = "Amazon MQ endpoint"
  value       = module.amazon_mq.mq_endpoint
}

output "mq_console_url" {
  description = "Amazon MQ web console URL"
  value       = module.amazon_mq.mq_console_url
}

output "ecs_cluster_name" {
  description = "ECS cluster name"
  value       = module.ecs.cluster_name
}

output "ecs_service_name" {
  description = "ECS service name"
  value       = module.ecs.service_name
}

output "mq_password_secret_arn" {
  description = "Secrets Manager ARN for MQ password"
  value       = module.amazon_mq.mq_password_secret_arn
  sensitive   = true
}

output "dns_record" {
  description = "Route 53 DNS record"
  value       = var.route53_zone_name != "" ? module.route53[0].dns_record : null
}
