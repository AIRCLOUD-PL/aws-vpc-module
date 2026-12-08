# Basic example: single AZ, one public subnet, one private subnet, NAT enabled.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "eu-west-1"
}

module "vpc" {
  source = "../.."

  vpc_name       = "basic-vpc-example"
  vpc_cidr_block = "10.0.0.0/16"

  public_subnets = {
    public-a = {
      cidr_block        = "10.0.0.0/24"
      availability_zone = "eu-west-1a"
    }
  }

  private_subnets = {
    private-a = {
      cidr_block        = "10.0.1.0/24"
      availability_zone = "eu-west-1a"
    }
  }

  enable_nat_gateway = true
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnet_ids" {
  value = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  value = module.vpc.private_subnet_ids
}

output "nat_gateway_id" {
  value = module.vpc.nat_gateway_id
}
