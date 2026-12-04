# Deploy AMP workspace and Grafana ECS Fargate
# Should be in persistent environment, but for now, deploy in ephemeral environment for testing

terraform {
  required_version = ">= 1.8.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    grafana = {
      source = "grafana/grafana"
      version = "~> 4.0"
    }
  }
}

data "aws_region" "current" {}
data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "grafana_amp_task" {
  statement {
    sid    = "AMPQuery"
    effect = "Allow"
    actions = [
      "aps:QueryMetrics",
      "aps:GetSeries",
      "aps:GetLabels",
      "aps:GetMetricMetadata",
    ]
    resources = [aws_prometheus_workspace.this.arn]
  }
}

locals {
  name  = "grafana-${var.env}"
  region = data.aws_region.current.name
  account_id = data.aws_caller_identity.current.account_id

  image = coalesce(
    var.container_image,
    "${local.account_id}.dkr.ecr.${local.region}.amazonaws.com/${var.ecr_cache_prefix}/grafana/grafana-oss:${var.grafana_version}"
  )
}

module "amp_workspace" {
  source = "../../../../modules/monitoring/amp-workspace"
  clustername = var.clustername
  environment = var.environment
}

# Deploy ECS Fargate
module "grafana_ecs" {
  source                       = "../../../modules/compute/fargate"
  repo                         = local.image
  aws_region                   = local.region
  appname                      = local.name
  app_port                     = var.grafana_port
  host_url                     = var.grafana_url
  protocol                     = var.protocol
  vpc_id                       = data.terraform_remote_state.foundation.outputs.vpc_id
  private_ecs_subnet_ids       = data.terraform_remote_state.foundation.outputs.private_subnet_id_list
  ecs_security_group_id        = data.terraform_remote_state.foundation.outputs.alb_securitygroup_id
  alb_arn                      = data.terraform_remote_state.app.outputs.alb_arn
  env                          = data.terraform_remote_state.foundation.outputs.app_env
  task_role_extra_policy_jsons = [data.aws_iam_policy_document.grafana_amp_task.json]
}

module "grafana_dashboards" {
  source          = "../../../../modules/monitoring/grafana"
  grafana_url     = module.grafana_ecs.host_url
  grafana_api_key = var.grafana_api_key
  dashboards_path = var.dashboards_path
}