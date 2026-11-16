
# lookup Latest Ubuntu 24.04 ARM64 image | build docker images supporting ARM

data "oci_core_images" "ubuntu_arm" {
  compartment_id           = var.compartment_ocid
  operating_system         = "Canonical Ubuntu"
  operating_system_version = "24.04"
  shape                    = "VM.Standard.E3.Flex"
  sort_by                  = "TIMECREATED"
  sort_order               = "DESC"
}



# official oci compute instance module 

module "compute-instance" {
  source  = "oracle-terraform-modules/compute-instance/oci"
  version = "2.4.1"

  compartment_ocid      = var.compartment_ocid
  instance_display_name = "${var.project_name}-server"
  instance_count        = 1
  ad_number             = 3 # availability domain (AZs)

  source_ocid  = data.oci_core_images.ubuntu_arm.images[0].id
  subnet_ocids = [var.public_subnet_id]

  public_ip = "EPHEMERAL"


  shape = "VM.Standard.E3.Flex"

  instance_flex_ocpus         = var.instance_ocpus
  instance_flex_memory_in_gbs = var.instance_ram

  ssh_public_keys = file(var.ssh_public_key_path)


  # runs our installation script on first run
  user_data = base64encode(templatefile("${path.module}/cloud-init.yaml", {
    cf_token = data.cloudflare_zero_trust_tunnel_cloudflared_token.this.token
  }))
}