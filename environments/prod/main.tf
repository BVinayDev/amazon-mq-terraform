terraform {
  backend "s3" {
    bucket         = "amazon-mq-terraform-state"
    key            = "environments/prod/terraform.tfstate"
    region         = "us-east-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}

module "amazon_mq_environment" {
  source = "../../"

  environment = "prod"

  # Load from terraform.tfvars
  aws_region           = var.aws_region
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  mq_instance_type     = var.mq_instance_type
  mq_deployment_mode   = var.mq_deployment_mode
  mq_engine_version    = var.mq_engine_version
  ecs_task_count       = var.ecs_task_count
  ecs_cpu              = var.ecs_cpu
  ecs_memory           = var.ecs_memory
  enable_dr            = var.enable_dr
  route53_zone_name    = var.route53_zone_name
  enable_autoscaling   = var.enable_autoscaling
  min_task_count       = var.min_task_count
  max_task_count       = var.max_task_count
  alert_email          = var.alert_email
}
