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
        ingress     = optional(list(object({
            from_port   = number
            to_port     = number
            protocol    = string
            cidr_blocks = list(string)
        })),[])
        egress      = optional(list(object({
            from_port   = number
            to_port     = number
            protocol    = string
            cidr_blocks = list(string)
        })),[])
        tags        = optional(map(string),{})
    })
  )
}