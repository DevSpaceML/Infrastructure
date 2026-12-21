terraform {
  backend "s3" {
    bucket = "dev-tf-state-910124594453-us-east-1-an"
    key = "dev/compute/ephemeral/foundation/terraform.tfstate"
    region = "us-east-1"
  }
}