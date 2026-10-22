# Security Lists (NACL for OCI)

# for public subnets | SSH inbound + all outbound
# zero web ports open (uses cloudflare tunnel)

resource "oci_core_security_list" "public" {
  compartment_id = var.compartment_ocid
  vcn_id         = module.vcn.vcn_id
  display_name   = "${var.project_name}-public-seclist"

  egress_security_rules {
    destination = var.internet_ip_range
    protocol    = "all"
  }

  ingress_security_rules {
    protocol = "6" # TCP
    source   = var.internet_ip_range
    tcp_options {
      min = 22
      max = 22
    }
  }
}


# for private subnets | all outbound via NAT, VCN-internal inbound only
resource "oci_core_security_list" "private" {
  compartment_id = var.compartment_ocid
  vcn_id         = module.vcn.vcn_id
  display_name   = "${var.project_name}-private-seclist"

  egress_security_rules {
    destination = var.internet_ip_range
    protocol    = "all"
  }

  ingress_security_rules {
    protocol = "all"
    source   = var.vcn_ip_range
  }
}