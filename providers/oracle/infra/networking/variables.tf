# ocid = oracle cloud id

variable "project_name"   { type = string }


variable "compartment_ocid" { type = string }

variable "tenancy_ocid" { type = string }



variable "vcn_ip_range" {
  type        = string
  default     = "10.0.0.0/16"
}

variable "internet_ip_range" {
  type        = string
  default     = "0.0.0.0/0"
}


variable "cloudflare_account_id" { type = string }

variable "cloudflare_tunnel_name" { 
  type        = string
  default     = "main-cloudflare-tunnel"
}
