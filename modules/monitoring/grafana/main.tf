# Grafana Data source
terraform {
  required_version = ">= 1.4.0"
  required_providers {  
    grafana = {
      source = "grafana/grafana"
      version = "~> 4.0"
    }
  }  
}

data "aws_region" "current" {}

data "aws_iam_user" "devops_admin" {
  user_name = var.devops_user
}

resource "aws_iam_role" "grafana_role" {
  name = "gf-assume-role"
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = "grafana.amazonaws.com"
        }
      },
    ]
  })
}

resource "aws_grafana_role_association" "viewers" {
  workspace_id = aws_grafana_workspace.this.id
  role = "VIEWER"
}

resource "aws_grafana_role_association" "gf_admins" {
  workspace_id = aws_grafana_workspace.this.id
  role = "ADMIN"
  group_ids = [data.aws_identitystore_group.gf_admins.group_id]
}

resource "grafana_data_source" "prometheus" {
  type = "prometheus"
  name = "amp-${var.env}"
  uid  = "amp-${var.env}"
  url  = var.prometheus_workspace_url
  json_data_encoded = jsonencode({
    httpMethod    = "POST"
    sigV4Auth     = true
    sigV4AuthType = "default"
    sigV4Region   = data.aws_region.current.region
  })
}

resource "grafana_folder" "k8monitor" {
  title = "k8monitor"
}

resource "grafana_dashboard" "k8_Overview" {
  folder = grafana_folder.k8monitor.id
  config_json = file("${path.module}/../dashboards/cluster_overview.json")
}


