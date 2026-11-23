variable "environment" {
  description = "EKS environment"
  type = string
  default = ""
}

variable "allowed_pr_envs" {
  description = "List of allowed environments for PR deployments"
  type        = list(string)
  default     = ["dev", "qa"]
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

variable "alb_securitygroup_id" {
  description = "ID of the security group for the ALB"
  type = string

}

variable "tg_port" {
  description = "Port for traefik"
  type = number
}

variable "traefik_health_port" {
  description = "Port for traefik health check"
  type = number
}

variable "clustername" {
  description = "Name of cluster"
  type        = string
}
