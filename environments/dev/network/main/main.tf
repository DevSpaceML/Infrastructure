terraform {
  required_version = ">= 1.4.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.36.0"
    }
    helm = {
      source  = "hashicorp/helm"
      version = ">= 2.0.0"
    }
    cloudflare = {
      source = "cloudflare/cloudflare"
      version = ">= 5.21"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "cloudflare" {}

module "dev_network" {
  source         = "../../../../modules/network/dev"
  environment    = var.environment
  cidr           = var.vpc_cidr
  subnet_newbits = var.subnet_newbits

  subnet_tiers = {
    public       = { index  = 0, routing = "igw" }
    data         = { index  = 1, routing = "none" }
    slfsvc       = { index  = 2, routing = "nat" }
    grafana      = { index  = 3, routing = "nat" }
  }

  security_groups = {
    alb = {
      description = "Shared ALB"
      ingress = {
        for c in var.ingress_cidrs : 
          "https-${replace(replace(c,".","-"),"/","-")}" => {
            description = "HTTPS from ${c}"
            from_port   = 443
            to_port     = 443
            cidr_ipv4   = c
          }
      }
      egress = {
        to-grafana = { from_port = 3000, to_port = 3000, peer = "grafana" }
        to-slfsvc  = { from_port = 8000, to_port = 8000, peer = "slfsvc" }
      }
    }

   grafana = {
      description = "grafana ECS"
      egress_all  = true
      ingress = {
        from-alb = { from_port = 3000, to_port = 3000, peer = "alb" }
      }
    }

   slfsvc = {
     description = "self service platform sg"
     egress_all  = true
     ingress = {
       from-alb = { from_port = 8000, to_port = 8000, peer = "alb" }
     }
   }

   rds = {
     description = "env rds database"
     ingress = {
      from-slfsvc  = {  from_port = 5432, to_port = 5432, peer = "slfsvc" }
      from-grafana = {  from_port = 5432, to_port = 5432, peer = "grafana" }
     }
   }

  }

}


