variable "aws_region" {
  type = string
  default = "us-east-1"
}

variable "vpc_id" {
  description = "Id of the deployment vpc"
  type = string
}

variable "env" {
  description = "deployment environment"
  type = string
}

variable "alb_arn" {
  description = "alb for deployment"
  type = string
}

variable "listener_arn" {
  description = "alb listener arn"
  type = string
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

variable "fargate" {
  type = map(object({
    appname                 = string
    host_url                = string
    repo                    = string
    port                    = number
    alb_arn                 = string
    protocol                = optional(string, "HTTP")
    subnet_id_list          = list(string)
    security_group_id       = string
  }))
}

