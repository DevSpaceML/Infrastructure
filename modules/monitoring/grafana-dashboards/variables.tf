variable "env" {
  description = "deployment environment"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "aws region"
  type        = string
  default     = "us-east-1"
}

variable "prometheus_workspace_url" {
  description = "Endpoint url for the amp workspace"
  type        = string 
}

variable "grafana_url" {
  description = "URL for the Grafana instance"
  type        = string
}

variable "grafana_api_key" {
  description = "API key for the Grafana instance"
  type        = string
}

variable "clustername" {
  description = "Name of the EKS cluster"
  type        = string
}