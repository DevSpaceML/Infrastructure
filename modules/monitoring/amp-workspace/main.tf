terraform {
  required_version = ">= 1.8.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
   }
}

locals {
  monitoring_namespace = "monitoring"
  prometheus_sa_name   = "prometheus-agent-svc-acc"
}

resource "aws_prometheus_workspace" "this" {
  alias = "${var.environment}-monitoring"

  tags = {
    Environment = var.environment
  }
}

resource "aws_iam_policy" "amp_write_policy" {
  name        = "${var.environment}-amp-policy"
  description = "IAM policy for Prometheus Agent to write to AMP workspace"

  policy = jsonencode(
    {
      Version = "2012-10-17"
      Statement = [
        {
          Effect = "Allow"
          Action = [
            "aps:RemoteWrite",
            "aps:GetSeries",
            "aps:GetLabels",
            "aps:GetMetricMetadata"
          ]
          Resource = aws_prometheus_workspace.this.arn
        },
      ]
    }
   )    
}

module "irsa_prometheus" {
  source = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts"
  version = "6.8.1"
  name = join("-", [substr(var.environment, 0, 10), "promagent-irsa"])
  oidc_providers = {
    main = {
      provider_arn = var.oidc_arn
      namespace_service_accounts = ["${local.monitoring_namespace}:${local.prometheus_sa_name}"]
    }
  }  
  policies = {
    amp_write_policy = aws_iam_policy.amp_write_policy.arn
  }
 
}

resource "kubernetes_service_account_v1" "prometheus" {
  metadata {
    name        = local.prometheus_sa_name
    namespace   = kubernetes_namespace_v1.monitoring.metadata[0].name
    labels      = {
      "app.kubernetes.io/name" = "prometheus-agent"
    }
    annotations = {
        "eks.amazonaws.com/role-arn" = module.irsa_prometheus.arn
    }
  }
}
