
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

variable "ecr_cache_prefix" {
  description = "prefix for ecr cache"
  type        = string
  default     = "docker-hub"
}

variable "grafana_version" {
  description = "grafana version"
  type        = string
  default     = "latest"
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
