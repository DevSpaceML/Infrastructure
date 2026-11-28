variable "environment" {
  description = "EKS environment"
  type = string
  default = ""
}

variable "projectname" {
  description = "EKS project name"
  type = string
  default = ""
}

variable "projinstance_id" {
  description = "EKS project instance. e.g pull request id"
  type = string
  default = null
}

variable "appdomain" {
  description = "app domain"
  type = string
  default = "salientapps.com"
}

variable "deploy_alb" {
  description = "Whether to deploy the ALB"
  type = bool
  default = false
}

variable "vpc_id" {
  description = "vpc project will deploy to"
  type = string
}

variable "alb_name" {
  description = "alb name"
  type = string
}

variable "alb_arn" {
  description = "Arn of k8 alb"
  type = string
}

variable "https_listener_arn" {
  description = "arn of the ALB's https listener"
}

variable "alb_securitygroup_id" {
  description = "ID of the security group for the ALB"
  type = string
}

variable "routes" {
  type = map(
    object(
      {
        port = number
        hosts = list(string)
        priority = number
        path_patterns = optional(list(string), [])
        protocol = optional(list(string), "HTTP")
        target_type = optional(string, "ip")
        deregsitration_delay = optional(number)
        health_check = option(
          object(
            {
              path = optional(string, "/healthz")
              port = optional(string, "traffic-port")
              matcher = optional(string, "200")
              interval = optional(number, 15)
              healthy_threshold = optional(number, 2)
              unhealthy_threshold = optional(number, 3)
            }
          )
        ,{})
      }
    )
  )
}
