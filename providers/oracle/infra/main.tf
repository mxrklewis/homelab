terraform {
  required_version = ">= 1.6.0"

  required_providers {
    oci = {
      source  = "oracle/oci"
      version = ">= 8.14.0"
    }

    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}


provider "oci" {
  tenancy_ocid     = var.tenancy_ocid
  user_ocid        = var.user_ocid
  fingerprint      = var.oci_fingerprint
  private_key_path = var.oci_private_key_path
  region           = var.oci_region
}


provider "cloudflare" {
  api_token = var.cloudflare_api_token
}



module "networking" {
  source = "./networking"

  project_name = var.project_name

  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid
}


module "compute" {
  source = "./compute"

  project_name = var.project_name

  compartment_ocid = var.compartment_ocid
  tenancy_ocid     = var.tenancy_ocid

  ssh_public_key_path = var.ssh_public_key_path

  cloudflare_account_id  = var.cloudflare_account_id
  cloudflare_tunnel_name = var.cloudflare_tunnel_name

  public_subnet_id = module.networking.public_subnet_id # get the output

  # optional
  instance_ocpus = var.instance_ocpus
  instance_ram   = var.instance_ram
}
