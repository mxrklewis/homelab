
# our VPC
module "vcn" {
  source  = "oracle-terraform-modules/vcn/oci"
  version = "4.0.0"

  compartment_id = var.compartment_ocid
  tenancy_id     = var.tenancy_ocid

  vcn_name                = "${var.project_name}-vcn"
  vcn_cidrs               = [var.vcn_ip_range]
  
  create_internet_gateway = true
  create_nat_gateway      = true  # free for oci

  lockdown_default_seclist = true # strips default security list rules automatically
}


# public subnet
resource "oci_core_subnet" "public" {
  compartment_id = var.compartment_ocid
  vcn_id         = module.vcn.vcn_id

  cidr_block     = "10.0.1.0/24"   # 10.0.1.0

  display_name   = "${var.project_name}-public-subnet"
  route_table_id = module.vcn.ig_route_id
  security_list_ids = [oci_core_security_list.public.id]
}


# private subnet 
resource "oci_core_subnet" "private" {
  compartment_id             = var.compartment_ocid
  vcn_id                     = module.vcn.vcn_id

  cidr_block                 = "10.0.2.0/24"   # 10.0.2.0

  display_name               = "${var.project_name}-private-subnet"
  route_table_id             = module.vcn.nat_route_id
  
  prohibit_public_ip_on_vnic = true   # enforces no public ip addresses
  security_list_ids = [oci_core_security_list.private.id]
}
