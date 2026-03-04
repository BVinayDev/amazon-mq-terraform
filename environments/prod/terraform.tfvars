environment = "prod"
aws_region  = "us-east-1"

vpc_cidr             = "10.3.0.0/16"
availability_zones   = ["us-east-1a", "us-east-1b", "us-east-1c"]

mq_instance_type   = "mq.m5.large"
mq_deployment_mode = "CLUSTER_MULTI_AZ"
mq_engine_version  = "3.11.20"

ecs_task_count = 5
ecs_cpu        = "1024"
ecs_memory     = "2048"

enable_autoscaling = true
min_task_count     = 5
max_task_count     = 100

enable_dr         = true
secondary_region  = "us-west-2"
route53_zone_name = "company.com"

alert_email = "prod-alerts@company.com"
