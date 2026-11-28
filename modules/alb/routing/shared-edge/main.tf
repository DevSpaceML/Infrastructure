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

locals {
  /* Configure hostnames */

  is_prod = var.environment == "prod"
  env_domain = local.is_prod ? var.appdomain : "${var.environment}.${var.appdomain}"

  default_dereg_delay = var.environment == "prod" ? 300 : 30
  
  routes = {
    for key, r in var.routes : key => merge( r, {
      label = (r.instance_id != null && r.instance_id != "" ) ? "${r.instance_id}-${coalesce(r.subdomain, key)}" : coalesce(r.subdomain, key)
      
      deregistration_delay = coalesce(r.deregistration_delay, local.default_dereg_delay)
      tg_name = format("%s-%s",
        trim(substr(replace("${var.environment}-${key}", "_", "-"), 0, 23), "-"),
        substr(md5("${var.vpc_id}-${r.port}-${coalesce(r.protocol, "HTTP")}-${coalesce(r.target_type, "ip")}"), 0, 8)
      )
     }
    ) 
  }

  route_hosts = {
    for key, r in local.routes : key => (
      r.hosts != null ? r.hosts :
      r.scope == "wildcard" ? ["*.${local.env_domain}"] :
      r.scope == "root"     ? ["${r.label}.${var.appdomain}"] :
                              ["${r.label}.${local.env_domain}"]
    )
  }
  
}

/* Target Group */

resource "aws_lb_target_group" "this" {
  for_each = local.routes

  name                 = each.value.tg_name
  port                 = each.value.port
  protocol             = each.value.protocol
  target_type          = each.value.target_type
  vpc_id               = var.vpc_id
  
  deregistration_delay = each.value.deregistration_delay

  health_check {
    port                = each.value.health_check.port
    protocol            = each.value.protocol
    path                = each.value.health_check.path
    matcher             = each.value.health_check.matcher
    interval            = each.value.health_check.interval
    healthy_threshold   = each.value.health_check.healthy_hreshold
    unhealthy_threshold = each.value.health_check.unhealthy_threshold
  }

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name         = local.each.hosts
    Environment  = var.environment
    hostname     = each.value.hosts
  }
}

resource "aws_lb_listener_rule" "this" {
  for_each = local.routes

  listener_arn = var.https_listener_arn
  priority     = each.value.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.this[each.key].arn
  }

  condition {
    host_header {
      values = each.value.hosts
    }
  }
}

