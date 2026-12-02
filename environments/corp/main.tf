terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.21"
    }
  }
}

/* Create ECR Pull Through for Docker Hub images  */

resource "aws_ecr_pull_through_cache_rule" "dockerhub" {
  ecr_repository_prefix = var.dockerhub_cache_prefix
  upstream_registry_url = "registry-1.docker.io"
  credential_arn        = var.docker_hub_secret
}

resource "aws_ecr_repository_creation_template" "dockerhub" {
  prefix = var.dockerhub_cache_prefix
  applied_for = ["PULL_THROUGH_CACHE"]
  image_tag_mutability = "MUTABLE"
  description = "ECR Pull Through Cache for Docker Hub images"

  lifecycle_policy = jsonencode({
    rules = [
      {
        rulePriority = 1
        description  = "Expire untagged images older than 30 days"
        selection    = {
          tagStatus     = "any"
          countType     = "sinceImagePushed"
          countUnit     = "days"
          countNumber   = 30
        }
        action       = {
          type = "expire"
        }
      }
    ]
  })
}