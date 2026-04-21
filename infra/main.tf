# this is in a completely different working dir

terraform {
  required_providers {
    aws = {
        source = "hashicorp/aws"
    }
  }

  required_version = "~> 1.15.0"
}


provider "aws" {
  region = var.infra_account_region
}



resource "aws_vpc" "main" {
  cidr_block = "10.0.0.0/16"    # 65,536 hosts

  # dns
  enable_dns_support = true
  enable_dns_hostnames = true 


  tags = {Name = "main-vpc"}    # keys must be in Sentence-case
}



# subnets
resource "aws_subnet" "public_subnet" {
  vpc_id = aws_vpc.main.id
  
  cidr_block = var.subnets.public.cidr
  availability_zone = var.subnets.public.az
  
  map_public_ip_on_launch = true   # resources here are accessible to the internet

  tags = {
    Name = "public-subnet"   # we use suffix 'subnet' bc resource has no name field
  }
}


resource "aws_subnet" "private_subnet" {
  vpc_id = aws_vpc.main.id

  cidr_block = var.subnets.private.cidr
  availability_zone = var.subnets.private.az

  tags = {
    Name = "private-subnet"
  }
}