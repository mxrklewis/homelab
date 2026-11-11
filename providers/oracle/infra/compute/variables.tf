# ocid = oracle cloud id

variable "project_name" { type = string }


# cloud config
variable "compartment_ocid" { type = string }

variable "tenancy_ocid" { type = string }

variable "ssh_public_key_path" { type = string }


variable "public_subnet_id" { type = string }



# cloudflare
variable "cloudflare_account_id" { type = string }

variable "cloudflare_tunnel_name" {
  type    = string
  default = "main-cloudflare-tunnel"
}



# compute server
variable "instance_ocpus" {
  description = "Number of Ampere ARM64 OCPUs"
  default     = 2

  # free tier can only give us 4 CPUs max
  validation {
    condition     = var.instance_ocpus >= 1 && var.instance_ocpus <= 4
    error_message = "instance_ocpus must be between 1 and 4 to stay within OCI always free limits."
  }
}


variable "instance_ram" {
  description = "RAM in GBs for the Ampere ARM64 instance."
  type        = number
  default     = 12

  # free tier can only give us 24 GB max
  validation {
    condition     = var.instance_ram >= 1 && var.instance_ram <= 24
    error_message = "instance_ram must be between 1 and 24 to stay within OCI always free limits."
  }
}
