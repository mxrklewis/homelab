# ADR 002: Use Cloud-Init for Day-Zero Host Bootstrapping

## Status
Accepted


## Context
A freshly provisioned OCI Ubuntu 24.04 ARM64 VM does not include Docker Engine, Docker Compose, or the latest OS security patches. We need a deterministic, reproducible way to bootstrap the host immediately after creation without manual SSH setup steps.

## Decision Drivers
- **Reproducibility:** 
Running `terraform destroy && terraform apply` must yield an identical, Docker-ready host.

- **Zero Extra Toolchain:**
Avoid introducing separate configuration-management control planes (Ansible, Chef, Puppet) for a single-host stack.

- **No Fragile Provisioners:** 
Avoid Terraform `remote-exec` provisioners, which require inbound SSH connectivity from the CI/local machine during `terraform apply` and break if the host moves to a private subnet.


## Considered Options

### Option 1: Declarative `cloud-init.yaml` via Instance `user_data` — *Chosen*
Pass a base64-encoded `#cloud-config` file into `module.compute.user_data` to run `apt update/upgrade`, install Docker Engine via the official script, and add `ubuntu` to the `docker` group.
- **Pros:** Native to OCI and Ubuntu; works identically in public or private subnets (outbound-only); zero external dependencies; version-controlled alongside Terraform.
- **Cons:** Runs asynchronously after `terraform apply` completes; debugging failures requires checking `/var/log/cloud-init-output.log` on the host.

### Option 2: Terraform `remote-exec` Provisioner
Use SSH inside a Terraform provisioner block to run shell commands during `terraform apply`.
- **Pros:** Synchronous—Terraform doesn't finish until Docker is installed.
- **Cons:** Explicitly discouraged by HashiCorp as a last resort; couples Terraform state to SSH network reachability; breaks completely if compute moves to a private subnet.

### Option 3: Custom Golden Image (Packer)
Pre-bake Docker into a custom OCI image using Packer and reference that image OCID in Terraform.
- **Pros:** Fastest boot time; zero runtime dependency on `get.docker.com` during boot.
- **Cons:** High maintenance overhead (requires rebuilding and rotating images for every Ubuntu/Docker security patch); overkill for a single-host deployment.


## Consequences
#### Positive
- Infrastructure remains 100% self-contained in Terraform with no secondary provisioning tools.
- Bootstrapping continues to work unchanged if the instance is moved into `oci_core_subnet.private`.

#### Negative
- Operators must wait for `cloud-init status --wait` to return `status: done` before running `docker compose up`.
- Changing `cloud-init.yaml` requires replacing the VM to take effect (immutable infrastructure behavior).



## Verification Criteria
- `cloud-init status --wait` exits with code `0` (`status: done`).
- `docker compose version` returns a valid v2.x version string when executed as user `ubuntu` without `sudo`.