
terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }

  required_version = "~> 1.15.0"
}


provider "aws" {
  region = var.aws_region
}



# Ensure we're inside management acc

resource "aws_organizations_organization" "this" {
  feature_set = "ALL" # our account now has full management rights
}


resource "aws_organizations_organizational_unit" "main" {
  name      = "main"
  parent_id = aws_organizations_organization.this.roots[0].id

}


# infra acc: holds our compute + network infrastructure
resource "aws_organizations_account" "infra" {
  name  = var.infra_account.name
  email = var.infra_account.email

  parent_id = aws_organizations_organizational_unit.main.id # lives in OU

}