variable "aws_region" {
  type = string
  default = "us-east-1"
}

variable "env" {
  description = "deployment environment"
  type = string
}

variable "repo" {
  description = "Name of repo"
  type = string
}

variable "appname" {
  description = "Name of app running in container"
  type = string
}

variable "protocol" {
  description = "required application protocol"
  type = string
}

variable "private_ecs_subnet_ids" {
  type = list(string)
  default = []
}

variable "ecs_security_group_id"  {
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

variable "app_port" {
  description = "port application runs on"
  type = number
}

variable "execution_role_extra_policy_jsons" {
  description = "Additional IAM policy json documents, merged into the execution role policy."
  type        = list(string)
  default     = []
}

variable "task_role_extra_policy_jsons" {
  description = "Additional IAM policy json documents, merged into the task role policy."
  type        = list(string)
  default     = []
}

