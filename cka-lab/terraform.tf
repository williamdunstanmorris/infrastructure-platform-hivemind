# Own state, separate from infrastructure/: `terraform destroy` here can only touch the lab.
terraform {
  required_version = ">1.16.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">=5.0.0"
    }
  }
  backend "s3" {
    bucket       = "terraform-479592483600-eu-central-1-an"
    key          = "cka-lab/tf-state.json"
    region       = "eu-central-1"
    encrypt      = true
    use_lockfile = true
  }
}
