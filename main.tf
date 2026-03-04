locals {
  common_tags = {
    Environment = var.environment
    Project     = "amazon-mq"
  }
  name_prefix = "amazon-mq-${var.environment}"
}

# VPC Module
module "vpc" {
  source = "./modules/vpc"

  name_prefix        = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  availability_zones   = var.availability_zones
  environment          = var.environment
}

# Security Groups Module
module "security_groups" {
  source = "./modules/security-groups"

  name_prefix = local.name_prefix
  vpc_id      = module.vpc.vpc_id
  environment = var.environment
}

# Amazon MQ Module
module "amazon_mq" {
  source = "./modules/amazon-mq"

  name_prefix            = local.name_prefix
  instance_type          = var.mq_instance_type
  deployment_mode        = var.mq_deployment_mode
  engine_version         = var.mq_engine_version
  subnet_ids             = module.vpc.private_subnet_ids
  security_group_ids     = [module.security_groups.mq_security_group_id]
  username               = var.mq_username
  environment            = var.environment
  alert_email            = var.alert_email

  depends_on = [module.security_groups]
}

# ECS Module
module "ecs" {
  source = "./modules/ecs"

  name_prefix            = local.name_prefix
  vpc_id                 = module.vpc.vpc_id
  subnet_ids             = module.vpc.private_subnet_ids
  security_group_id      = module.security_groups.ecs_security_group_id
  task_count             = var.ecs_task_count
  cpu                    = var.ecs_cpu
  memory                 = var.ecs_memory
  mq_endpoint            = module.amazon_mq.mq_endpoint
  mq_username            = var.mq_username
  mq_password_secret_arn = module.amazon_mq.mq_password_secret_arn
  app_image_tag          = var.app_image_tag
  environment            = var.environment
  enable_autoscaling     = var.enable_autoscaling
  min_task_count         = var.min_task_count
  max_task_count         = var.max_task_count

  depends_on = [module.amazon_mq]
}

# Route 53 Module (skip for dev if not needed)
module "route53" {
  count  = var.route53_zone_name != "" ? 1 : 0
  source = "./modules/route53"

  name_prefix       = local.name_prefix
  mq_endpoint       = module.amazon_mq.mq_endpoint
  route53_zone_name = var.route53_zone_name
  environment       = var.environment

  depends_on = [module.amazon_mq]
}

# DR Configuration for Production
module "vpc_dr" {
  count = var.enable_dr ? 1 : 0
  providers = {
    aws = aws.secondary
  }
  source = "./modules/vpc"

  name_prefix        = "${local.name_prefix}-dr"
  vpc_cidr             = "10.1.0.0/16"
  availability_zones   = ["us-west-2a", "us-west-2b"]
  environment          = "${var.environment}-dr"
}

module "security_groups_dr" {
  count = var.enable_dr ? 1 : 0
  providers = {
    aws = aws.secondary
  }
  source = "./modules/security-groups"

  name_prefix = "${local.name_prefix}-dr"
  vpc_id      = module.vpc_dr[0].vpc_id
  environment = "${var.environment}-dr"
}

module "amazon_mq_dr" {
  count = var.enable_dr ? 1 : 0
  providers = {
    aws = aws.secondary
  }
  source = "./modules/amazon-mq"

  name_prefix            = "${local.name_prefix}-dr"
  instance_type          = var.mq_instance_type
  deployment_mode        = var.mq_deployment_mode
  engine_version         = var.mq_engine_version
  subnet_ids             = module.vpc_dr[0].private_subnet_ids
  security_group_ids     = [module.security_groups_dr[0].mq_security_group_id]
  username               = var.mq_username
  environment            = "${var.environment}-dr"
  alert_email            = var.alert_email

  depends_on = [module.vpc_dr, module.security_groups_dr]
}
