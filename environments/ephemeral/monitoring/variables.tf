
variable "region" {
  description = "aws region"
  type        = string
  default     = "us-east-1"
}

variable "env" {
  description = "deployment environment"
  type        = string
  default     = "dev"
}

variable "container_image" {
  description = "container image"
  type        = string
  default     = null
}

variable "monitor_appname" {
  description = "name of the monitoring application"
  type        = string
  default     = "grafana"
}

variable "grafana_port" {
  description = "app port"
  type        = number
}

variable "grafana_url" {
  description = "url of grafana portal"
  type        = string
  default     = "grafana.dev.salientapps.com"
}

variable "protocol" {
  description = "default grafana port"
  type = string
  default = "HTTP"
}
