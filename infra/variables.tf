
variable "infra_account_region" {}


variable "subnets" {
  type = map(map(string))

  # structure
  default = {
    subnet = {
      cidr = ""
      az = ""
    }}
}