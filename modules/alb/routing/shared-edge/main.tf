terraform {
  required_providers {
    aws = {
            source  = "hashicorp/aws"
            version = "~> 5.0"
      }
      cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.26.0"
      }
  }
}

data "aws_lb" "shared_alb" {
  count = var.deploy_alb ? 1 : 0
  arn = var.alb_arn
}

locals {
  is_prod = var.environment == "prod"
  is_pr_instance = var.projinstance_id != null && var.projinstance_id != ""
  env_domain = local.is_prod ? var.appdomain : "${var.environment}.${var.appdomain}"

  label      = local.is_pr_instance ? "${var.projinstance_id}-${var.projectname}" : "${var.projectname}"
  fqdn       = local.is_prod ? local.env_domain : "${local.label}.${local.env_domain}"
  tg_name    = "tg-${substr(md5(local.fqdn), 0, 12)}"
  alb_arn    = var.deploy_alb ? data.aws_lb.shared_alb[0].arn : var.alb_arn
}


/* Target Group */
resource "aws_lb_target_group" "this" {
  name        = local.tg_name
  port        = var.tg_port
  protocol    = "HTTP"
  vpc_id      = var.vpc_id
  target_type = "ip"
  deregistration_delay = 30

  health_check {
    port                = "traffic-port"
    protocol            = "HTTP"
    path                = "/healthz"
    matcher             = "200"
    interval            = 15
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  lifecycle {
    create_before_destroy = true
    precondition {
    condition = (
      var.projinstance_id == null ||
      var.projinstance_id == "" ||
      contains(var.allowed_pr_envs, var.environment)
    )
    error_message = "PR instances (projinstance_id=${var.projinstance_id != null ? var.projinstance_id : ""}) are only allowed in: ${join(", ", var.allowed_pr_envs)}. Got environment=${var.environment}."
  }
  }

  tags = {
    Name        = local.fqdn
    Environment = var.environment
    hostname     = local.fqdn
  }

}

