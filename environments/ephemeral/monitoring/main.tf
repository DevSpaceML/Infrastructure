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

module "amp_workspace" {
  source = "../../../../modules/monitoring/amp-workspace"
  clustername = var.clustername
  environment = var.environment
}

# Deploy ECS Fargate
module "grafana_ecs" {
  source                 = "../../../modules/compute/fargate"
  repo                   = var.grafana_image
  app_port               = var.grafana_port
  host_url               = var.grafana_url
  protocol               = var.protocol
  vpc_id                 = data.terraform_remote_state.foundation.outputs.vpc_id
  appname                = data.terraform_remote_state.foundation.outputs.projectname
  private_ecs_subnet_ids = data.terraform_remote_state.foundation.outputs.private_subnet_id_list
  ecs_security_group_id  = data.terraform_remote_state.foundation.outputs.alb_securitygroup_id
  alb_arn                = data.terraform_remote_state.app.outputs.alb_arn
  env                    = data.terraform_remote_state.foundation.outputs.app_env
}