
variable "aws_region" {type = string}

variable "infra_account" {
  type = map(string) 

  default = {
    "name" = "infra"   # no default email
  }
}

