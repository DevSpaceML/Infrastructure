data "terraform_remote_state" "dev_network" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/network/main/terraform.tfstate"
        region = "us-east-1"
    }
}


data "terraform_remote_state" "dev_alb" {
    backend = "s3"
    config = {
        bucket = "dev-tf-state-910124594453-us-east-1-an"
        key    = "dev/alb/main/terraform.tfstate"
        region = "us-east-1"
    }
}
