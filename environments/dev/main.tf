terraform {
  required_version = ">= 1.17.3"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.36.0"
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

/* sort output variables */
locals {
  sec_grps          = module.network.security_groups
  grafana_to_port   = one(local.sec_grps.grafana.ingress).to_port
  grafana_from_port = one(local.sec_grps.grafana.ingress).from_port
  grafana_protocol  = one(local.sec_grps.grafana.ingress).protocol

  slfsvc_to_port    = one(local.sec_grps.slfsvc.ingress).to_port
  slfsvc_from_port  = one(local.sec_grps.slfsvc.ingress).from_port
  slfsvc_protocol   = one(local.sec_grps.slfsvc.ingress).protocol
}

module "network" {
  source         = "../../modules/network/dev"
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

module "certs" {
  source = "../../modules/security/certs/alb-certs"
}

module "cert_validation" {
  source                   = "../../modules/security/certs/alb-certs"
  cert_arn                 = module.certs.acm_cert_arn
  cert_validation_options  = module.certs.acm_cert_validation_options
  domain_names             = module.certs.domain_names
  appdomain                = module.certs.appdomain
}

module "alb" {
  source                 = "../../modules/alb/dev/main"
  cert_arn               = module.certs.acm_cert_arn
  alb_sg_id              = module.network.alb_security_group_id
  vpc_id                 = module.network.vpc_id
  domain_name            = module.certs.appdomain
  public_dev_subnet_list = module.network.public_subnet_id_list
}

module "dns" {
  source = "../../modules/dns/cloudflare-dev-main"
  alb_dns_name = module.alb.dev_alb_dns_name
  cert_arn     = module.certs.acm_cert_arn
  domain_names = module.certs.domain_names
}

module "iam" {
  source = "../../modules/security/iam/dev"
}

module "ecs_fargate" {
  source                 = "../../modules/compute/fargate"
  aws_region             = var.region
  env                    = var.environment
  vpc_id                 = module.network.vpc_id
  listener_arn           = module.alb.aws_lb_listener_arn
  alb_arn                = module.alb.alb_arn
  fargate = {
    slfsvc = {
      appname  = var.appname
      host_url = 
      repo     = 
      port     = locals.slfsvc_to_port
      alb_arn  = module.alb.alb_arn
      protocol =
      subnet_id_list    = module.network.subnet_id_list
      security_group_id = sec_grp_list.slfsvc
    }
    grafana = {

    }
  }
}
