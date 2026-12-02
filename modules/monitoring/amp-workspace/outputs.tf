
output "amp_workspace_id" {
  value = aws_prometheus_workspace.this.id
}

output "amp_arn" {
  value = aws_prometheus_workspace.this.arn
}

output "amp_endpoint" {
  value = aws_prometheus_workspace.this.prometheus_endpoint
}

output "amp_namespace" {
  value = aws_prometheus_workspace.this.alias
}

output "irsa_role_arn" {
  value = module.irsa_prometheus.arn
}
