environment = "dev"
aws_region  = "us-east-1"

vpc_cidr             = "10.0.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b"]

mq_instance_type   = "mq.t3.micro"
mq_deployment_mode = "SINGLE_INSTANCE"
mq_engine_version  = "3.11.20"

ecs_task_count = 1
ecs_cpu        = "256"
ecs_memory     = "512"

enable_dr         = false
route53_zone_name = ""

alert_email = "dev-alerts@company.com"
