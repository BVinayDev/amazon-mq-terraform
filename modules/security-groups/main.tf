resource "aws_security_group" "ecs_tasks" {
  name        = "${var.name_prefix}-ecs-tasks-sg"
  description = "Security group for ECS tasks to access Amazon MQ"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-ecs-tasks-sg"
  }
}

resource "aws_security_group_rule" "ecs_to_mq" {
  type                     = "egress"
  from_port                = 5671
  to_port                  = 5671
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.mq.id
  security_group_id        = aws_security_group.ecs_tasks.id
  description              = "Allow ECS tasks to connect to Amazon MQ on AMQPS"
}

resource "aws_security_group_rule" "ecs_to_https" {
  type              = "egress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = aws_security_group.ecs_tasks.id
  description       = "Allow HTTPS for AWS API calls"
}

resource "aws_security_group" "mq" {
  name        = "${var.name_prefix}-amazonmq-sg"
  description = "Security group for Amazon MQ broker"
  vpc_id      = var.vpc_id

  tags = {
    Name = "${var.name_prefix}-amazonmq-sg"
  }
}

resource "aws_security_group_rule" "mq_from_ecs" {
  type                     = "ingress"
  from_port                = 5671
  to_port                  = 5671
  protocol                 = "tcp"
  source_security_group_id = aws_security_group.ecs_tasks.id
  security_group_id        = aws_security_group.mq.id
  description              = "Allow AMQPS from ECS tasks"
}

resource "aws_security_group_rule" "mq_console" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks       = [data.aws_vpc.main.cidr_block]
  security_group_id = aws_security_group.mq.id
  description       = "Allow HTTPS web console from VPC"
}

data "aws_vpc" "main" {
  id = var.vpc_id
}
