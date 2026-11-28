output "tgtgrp_arn" {
  value = aws_lb_target_group.traefik.arn
}

output "hostnames" {
  description = "hostnames per route"
  value = { for n,rte in local.routes : n => rte }
}

output "flattened_hostnames" {
  description = "flattened hostnames"
  value = [for r in local.routes : r.hosts] 
}