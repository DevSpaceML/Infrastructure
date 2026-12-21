data "terraform_remote_state" "dev_iam" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/iam/eks/terraform.tfstate"
        region = "us-east-1"
    }
}

data "terraform_remote_state" "dev_cluster" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/compute/eks_cluster/terraform.tfstate"
        region = "us-east-1"
    }
}

data "terraform_remote_state" "dev_vpc" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/network/main/terraform.tfstate"
        region = "us-east-1"
    }
}

data "terraform_remote_state" "cluster_network" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/network/cluster/terraform.tfstate"
        region = "us-east-1"
    }
}