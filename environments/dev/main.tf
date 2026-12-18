terraform {
  required_version = ">= 1.9"
  backend "s3" {
    key    = "dev/terraform.tfstate"
    region = "eu-west-2"
  }
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-2"
  default_tags {
    tags = local.tags
  }
}

locals {
  tags = {
    environment = "dev"
    managed-by  = "terraform"
  }
}

module "network" {
  source = "../../modules/network"
  name   = "dev"
  tags   = local.tags
}
