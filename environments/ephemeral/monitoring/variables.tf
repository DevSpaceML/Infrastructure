
variable "grafana_port" {
  description = "app port"
  type        = number
}

variable "grafana_image" {
  description = "latest app image in the repo"
  type = string
}

variable "repo" {
  description = "repo for ecs image"
  type        = string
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
