# must be declared locally since they are non-hashiform providerw
# they don't start with hashicorp/x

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