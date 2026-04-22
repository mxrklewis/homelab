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



# vpc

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
  
  cidr_block = var.subnets.public.ip_range
  availability_zone = var.subnets.public.az
  
  map_public_ip_on_launch = false   # give resources stable EIPs, only when necessary 

  tags = {
    Name = "public-subnet"   # we use suffix 'subnet' bc resource has no name field
  }
}


resource "aws_subnet" "private_subnet" {
  vpc_id = aws_vpc.main.id

  cidr_block = var.subnets.private.ip_range
  availability_zone = var.subnets.private.az

  tags = {
    Name = "private-subnet"
  }
}




# nacl

# auto-configured upon creating a subnet
# default: allows all traffic in and out (which is what we want, as it is)
# we use this for all our subnets 




# route tables: leave the default (holds local route)

resource "aws_route_table" "public_route_table" {
  vpc_id = aws_vpc.main.id

  route {
      cidr_block = var.internet_ip_range
      gateway_id = aws_internet_gateway.igw.id
  }

  tags = {
    Name = "public-route-table"
  }
}

resource "aws_route_table_association" "assign_public_route_table" {
  route_table_id = aws_route_table.public_route_table.id
  subnet_id = aws_subnet.public_subnet.id
}


# private RT to be done later when we include a NAT gateway or load balancer



# internet gateway 

# NB: a router NOT a server | does not live in subnet | gate of VPC | does not need a public IP
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id

  tags = {
    Name = "main-gateway"
  }
}