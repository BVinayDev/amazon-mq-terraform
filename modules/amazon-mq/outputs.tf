output "mq_broker_id" {
  value = aws_mq_broker.main.id
}

output "mq_endpoint" {
  value = aws_mq_broker.main.instances[0].endpoints[0]
}

output "mq_console_url" {
  value = aws_mq_broker.main.instances[0].console_url
}

output "mq_password_secret_arn" {
  value     = aws_secretsmanager_secret.mq_credentials.arn
  sensitive = true
}
