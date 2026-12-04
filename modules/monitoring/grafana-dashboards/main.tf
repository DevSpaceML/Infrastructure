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

provider "grafana" {
  url  = var.grafana_url
  auth = var.grafana_api_key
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
    sigV4Region   = var.region
    timeInterval  = "30s"
  })
}

resource "grafana_folder" "k8monitor" {
  title = "k8monitor"
}

resource "grafana_dashboard" "k8_Overview" {
  folder      = grafana_folder.k8monitor.uid
  overwrite   = true
  config_json = file("${path.module}/cluster_overview.json")
}