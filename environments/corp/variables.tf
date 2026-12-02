variable "appdomain" {
  description = "apex domain"
  type = string
}

variable "docker_hub_secret" {
  description = "arn of docker hub secret"
  type        = string
}

variable "dockerhub_cache_prefix" {
  description = "prefix for dockerhub cache"
  type        = string
  default     = "docker-hub"
}