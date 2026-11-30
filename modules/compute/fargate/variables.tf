variable "aws_region" {
  type = string
  default = "us-east-1"
}

variable "env" {
  description = "deployment environment"
  type = string
}

variable "ecr_repo" {
  description = "Name of repo"
  type = string
}

variable "container_image" {
  description = "latest app image in the repo"
  type = string
}

variable "appname" {
  description = "Name of app running in container"
  type = string
}

variable "private_ecs_subnet_ids" {
  type = list(string)
  default = []
}

variable "ecs_security_group_id"  {
  type = string
}

variable "app_port" {
  description = "port application runs on"
  type = number
}

variable "app_protocol" {
  description = "application protocol"
  type = string
}

variable "vpc_id" {
  description = "vpc ID"
  type = string
}

variable "alb_arn" {
  description = "arn of alb"
  type = string
}

variable "host_url" {
  description = "host url of ecs deployment"
  type        = string
}
