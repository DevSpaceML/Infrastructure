
variable "appdomain" {
  description = "Domain name for the application"
  type = string
  default = "salientapps.com"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "us-east-1"
}

variable "vpc_cidr" {
  description = "Cidr of vpc"
  type        = string
  default     = "10.0.0.0/16" 
}

variable "subnet_newbits" {
  description = "Newbits"
  type = number
  default = 4
}

variable "ingress_cidrs" {
  description = "cidr of ingress"
  type = list(string)
  default = [ ]
}