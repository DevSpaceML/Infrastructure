# routing
output tgtgrp_arn {
  value = module.ephmrl_routing.tgtgrp_arn
}

output "hostname" {
  value = module.ephmrl_routing.hostname
}

output "alb_arn" {
  value = local.alb.arn
}

output "app_env" {
  value = var.environment
}
