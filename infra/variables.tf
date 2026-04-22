
variable "infra_account_region" {}


variable "subnets" {
  type = map(map(string))

  # structure
  default = {
    subnet = {
      ip_range = ""
      az = ""
    }}
}

variable "internet_ip_range" {
  default = "0.0.0.0/0"
}