variable "domain" {
  description = "Domain name for the application"
  type = string
  default = "salientapps.com"
}

variable "cidr" {
  description = "CIDR block for the Dev VPC"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "subnet_newbits" {
    description = "Number of new bits to use for subnetting"
    type        = number
}

variable "tags" {
  description = "Tags to apply to resources"
  type        = map(string)
  default     = {}
}

variable subnet_tiers {
  description = "Subnet tiers to create in every AZ"
  type = map(
    object({
        index    = number
        routing  = optional(string,"none")
        tags     = optional(map(string),{})
    })
  )
}

variable "nat_mode" {
  description = "NAT Gateway mode: single or multiple"
  type        = string
  default     = "single"
}

variable "nat_tier" {
  description = "name of the tier"
  type = string
  default = "public"
}

variable "security_groups" {
  description = "Security groups to create"
  type = map(
    object({
        description = string
        egress_all  = optional(bool, false)
        ingress     = optional(map(object({
            from_port   = optional(number)
            to_port     = optional(number)
            protocol    = optional(string, "tcp")
            cidr_ipv4   = optional(string)
            peer        = optional(string)
            self        = optional(bool, false)
        })),{})
        egress      = optional(map(object({
            from_port   = optional(number)
            to_port     = optional(number)
            protocol    = optional(string, "tcp")
            cidr_ipv4   = optional(string)
            peer        = optional(string)
            self        = optional(bool, false)
        })),{})
        tags        = optional(map(string),{})
    })
  )
}