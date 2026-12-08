# Complete example: 3 Availability Zones, 3 public + 3 private subnets,
# NAT enabled, with explicit tags.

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

  vpc_name       = "complete-vpc-example"
  vpc_cidr_block = "10.1.0.0/16"

  public_subnets = {
    public-a = {
      cidr_block        = "10.1.0.0/24"
      availability_zone = "eu-west-1a"
    }
    public-b = {
      cidr_block        = "10.1.1.0/24"
      availability_zone = "eu-west-1b"
    }
    public-c = {
      cidr_block        = "10.1.2.0/24"
      availability_zone = "eu-west-1c"
    }
  }

  private_subnets = {
    private-a = {
      cidr_block        = "10.1.10.0/24"
      availability_zone = "eu-west-1a"
    }
    private-b = {
      cidr_block        = "10.1.11.0/24"
      availability_zone = "eu-west-1b"
    }
    private-c = {
      cidr_block        = "10.1.12.0/24"
      availability_zone = "eu-west-1c"
    }
  }

  enable_nat_gateway = true

  tags = {
    Environment = "test"
    Example     = "Complete"
  }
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
