terraform {
  backend "s3" {
    bucket = "dev-tf-state-910124594453-us-east-1-an"
    key = "dev/compute/ecs_fargate/terraform.tfstate"
    region = "us-east-1"
  }
}