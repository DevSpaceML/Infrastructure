output "target_group_arns" {
  description = "Map of target group ARNs keyed by for_each key"
  value       = { for k, tg in aws_lb_target_group.this : k => tg.arn }
}

output "hostnames" {
  description = "hostnames per route"
  value = { for n,rte in local.routes : n => rte }
}

output "flattened_hostnames" {
  description = "flattened hostnames"
  value = [for r in local.routes : r.hosts] 
}