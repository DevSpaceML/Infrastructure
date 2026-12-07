# routing
output tgtgrp_arns {
  value = module.ephmrl_routing.target_group_arns
}

output "hostnames" {
  value = module.ephmrl_routing.hostnames
}

output "alb_arn" {
  value = local.alb.alb_arn
}

output "app_env" {
  value = var.environment
}
