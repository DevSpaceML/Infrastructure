data "terraform_remote_state" "foundation" {
    backend = "s3"
    config = {
      bucket = "dev-tf-state-910124594453-us-east-1-an"
      key    = "dev/compute/ephemeral/foundation/terraform.tfstate"
      region = "us-east-1"
    }
}

data "terraform_remote_state" "app" {
  backend = "s3"
  config = {
     bucket = "dev-tf-state-910124594453-us-east-1-an"
     key    = "dev/compute/ephemeral/app/terraform.tfstate"
      region = "us-east-1"
  }
}
