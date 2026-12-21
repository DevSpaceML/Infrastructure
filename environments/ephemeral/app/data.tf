data "terraform_remote_state" "cluster" {
  backend = "s3"
  config = {
    bucket = "dev-tf-state-910124594453-us-east-1-an"
    key = "dev/compute/ephemeral/terraform.tfstate"
    region = "us-east-1"
  }
}

data "terraform_remote_state" "network" {
  backend = "s3"
  config = {
    bucket = "dev-tf-state-910124594453-us-east-1-an"
    key = "dev/network/cluster/terraform.tfstate"
    region = "us-east-1"
  }
}

data "terraform_remote_state" "alb" {
  backend = "s3"
  config = {
    bucket = "dev-tf-state-910124594453-us-east-1-an"
    key = "dev/alb/eks-shared-alb/terraform.tfstate"
    region = "us-east-1"
  }
}