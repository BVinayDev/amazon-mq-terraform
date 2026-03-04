resource "random_password" "mq_password" {
  length           = 32
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "aws_secretsmanager_secret" "mq_credentials" {
  name                    = "${var.name_prefix}-mq-credentials"
  description             = "Credentials for Amazon MQ broker"
  recovery_window_in_days = var.environment == "prod" ? 30 : 7

  tags = {
    Name = "${var.name_prefix}-mq-credentials"
  }
}

resource "aws_secretsmanager_secret_version" "mq_credentials" {
  secret_id = aws_secretsmanager_secret.mq_credentials.id
  secret_string = jsonencode({
    username = var.username
    password = random_password.mq_password.result
  })
}

resource "aws_mq_broker" "main" {
  broker_name        = "${var.name_prefix}-broker"
  engine_type        = "RabbitMQ"
  engine_version     = var.engine_version
  host_instance_type = var.instance_type
  deployment_mode    = var.deployment_mode

  subnet_ids         = var.subnet_ids
  security_groups    = var.security_group_ids

  publicly_accessible = false
  auto_minor_version_upgrade = true

  maintenance_window_start_time {
    day_of_week = var.maintenance_day
    time_of_day = var.maintenance_time
    time_zone   = "UTC"
  }

  user {
    username = var.username
    password = random_password.mq_password.result
  }

  logs {
    general = true
    audit   = var.environment == "prod" ? true : false
  }

  tags = {
    Name        = "${var.name_prefix}-broker"
    Environment = var.environment
  }
}

resource "aws_cloudwatch_metric_alarm" "mq_memory" {
  alarm_name          = "${var.name_prefix}-mq-high-memory"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "RabbitMQMemUsed"
  namespace           = "AWS/AmazonMQ"
  period              = 300
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "This metric monitors Amazon MQ memory utilization"
  alarm_actions       = var.alert_email != "" ? [aws_sns_topic.mq_alerts[0].arn] : []

  dimensions = {
    Broker = aws_mq_broker.main.id
  }

  tags = {
    Name = "${var.name_prefix}-mq-memory-alarm"
  }
}

resource "aws_sns_topic" "mq_alerts" {
  count = var.alert_email != "" ? 1 : 0
  name  = "${var.name_prefix}-mq-alerts"

  tags = {
    Name = "${var.name_prefix}-mq-alerts"
  }
}

resource "aws_sns_topic_subscription" "mq_alerts_email" {
  count     = var.alert_email != "" ? 1 : 0
  topic_arn = aws_sns_topic.mq_alerts[0].arn
  protocol  = "email"
  endpoint  = var.alert_email
}
