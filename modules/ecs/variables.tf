variable "name_prefix" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "task_count" {
  type    = number
  default = 1
}

variable "cpu" {
  type = string
}

variable "memory" {
  type = string
}

variable "mq_endpoint" {
  type = string
}

variable "mq_username" {
  type = string
}

variable "mq_password_secret_arn" {
  type = string
}

variable "app_image_tag" {
  type = string
}

variable "environment" {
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
