# ocid = oracle cloud id

variable "project_name" { type = string }



# authentication

variable "tenancy_ocid" { type = string }

variable "user_ocid" { type = string }


variable "compartment_ocid" { type = string }

variable "oci_region" { type = string }

variable "ssh_public_key_path" { type = string }


variable "oci_fingerprint" {
  description = "Fingerprint of the OCI API public key."
  type        = string
}

variable "oci_private_key_path" {
  description = "Local path to your OCI API private key (.pem)."
  type        = string
}



# networking

variable "vcn_ip_range" { default = "10.0.0.0/16" }

variable "internet_ip_range" { default = "0.0.0.0/0" }

# variable "public_subnet_id" does not exist here since its passed in main.tf



# compute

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



# cloudflare

variable "cloudflare_account_id" { type = string }

variable "cloudflare_tunnel_name" { 
  type        = string
  default     = "main-cloudflare-tunnel"
}

variable "cloudflare_api_token" {
  description = "Cloudflare API Token with Account:Cloudflare Tunnel:Edit permissions."
  type        = string
  sensitive   = true
}
