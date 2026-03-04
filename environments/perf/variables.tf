variable "aws_region" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "availability_zones" {
  type = list(string)
}

variable "mq_instance_type" {
  type = string
}

variable "mq_deployment_mode" {
  type = string
}

variable "mq_engine_version" {
  type = string
}

variable "ecs_task_count" {
  type = number
}

variable "ecs_cpu" {
  type = string
}

variable "ecs_memory" {
  type = string
}

variable "enable_dr" {
  type = bool
}

variable "route53_zone_name" {
  type = string
}

variable "enable_autoscaling" {
  type    = bool
  default = false
}

variable "min_task_count" {
  type    = number
  default = 1
}

variable "max_task_count" {
  type    = number
  default = 10
}

variable "alert_email" {
  type    = string
  default = ""
}
