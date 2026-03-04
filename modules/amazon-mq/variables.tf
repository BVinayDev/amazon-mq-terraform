variable "name_prefix" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "deployment_mode" {
  type = string
}

variable "engine_version" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_ids" {
  type = list(string)
}

variable "username" {
  type = string
}

variable "environment" {
  type = string
}

variable "maintenance_day" {
  type    = string
  default = "SUNDAY"
}

variable "maintenance_time" {
  type    = string
  default = "03:00"
}

variable "alert_email" {
  type    = string
  default = ""
}
