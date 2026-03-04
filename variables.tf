variable "environment" {
  description = "Environment name (dev, qa, perf, prod)"
  type        = string
  validation {
    condition     = contains(["dev", "qa", "perf", "prod"], var.environment)
    error_message = "Environment must be one of: dev, qa, perf, prod."
  }
}

variable "aws_region" {
  description = "Primary AWS region"
  type        = string
  default     = "us-east-1"
}

variable "secondary_region" {
  description = "Secondary AWS region for DR (prod only)"
  type        = string
  default     = "us-west-2"
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}

variable "mq_instance_type" {
  description = "Amazon MQ instance type"
  type        = string
  default     = "mq.t3.micro"
}

variable "mq_deployment_mode" {
  description = "MQ deployment mode"
  type        = string
  default     = "SINGLE_INSTANCE"
}

variable "mq_engine_version" {
  description = "RabbitMQ engine version"
  type        = string
  default     = "3.11.20"
}

variable "ecs_task_count" {
  description = "Number of ECS tasks to run"
  type        = number
  default     = 1
}

variable "ecs_cpu" {
  description = "ECS task CPU units"
  type        = string
  default     = "256"
}

variable "ecs_memory" {
  description = "ECS task memory (MiB)"
  type        = string
  default     = "512"
}

variable "enable_dr" {
  description = "Enable disaster recovery (multi-region)"
  type        = bool
  default     = false
}

variable "route53_zone_name" {
  description = "Route 53 hosted zone name"
  type        = string
  default     = "company.com"
}

variable "mq_username" {
  description = "MQ admin username"
  type        = string
  default     = "mqadmin"
  sensitive   = true
}

variable "app_image_tag" {
  description = "Docker image tag for application"
  type        = string
  default     = "latest"
}

variable "enable_autoscaling" {
  description = "Enable ECS auto scaling"
  type        = bool
  default     = false
}

variable "min_task_count" {
  description = "Minimum ECS task count"
  type        = number
  default     = 1
}

variable "max_task_count" {
  description = "Maximum ECS task count"
  type        = number
  default     = 10
}

variable "alert_email" {
  description = "Email for CloudWatch alerts"
  type        = string
  default     = ""
}
