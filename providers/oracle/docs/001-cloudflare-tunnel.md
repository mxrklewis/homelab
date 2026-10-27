# ADR 001: Use Cloudflare Tunnel for Public Web Ingress

## Status
Accepted


## Context
Exposing a multi-container web application on Oracle Cloud Infrastructure (OCI) requires routing public internet traffic to internal container ports with TLS encryption. 

On OCI, traditional ingress forces operators to manage two separate firewall layers (OCI VCN Security Lists and host-level Ubuntu `iptables`), expose the VM's origin IPv4 address, and automate TLS certificate issuance and renewal.

How should we terminate TLS and route public traffic to our containers with minimal attack surface and operational overhead?


## Decision Drivers
- **Minimal Attack Surface:** 
Zero inbound web ports (`80`, `443`, or custom application ports) open on the host or VCN.

- **Origin IP Obfuscation:** 
Prevent direct-to-origin DDoS attacks and port scanning against the VM's public IP.

- **Portability:** 
Ingress architecture should remain identical if compute migrates from OCI to AWS, Hetzner, or on-premises hardware.

- **Zero-Cost TLS Automation:** 
Automatic HTTPS without maintaining Certbot cron jobs or reverse-proxy certificate stores.



## Considered Options
### Option 1: Cloudflare Zero Trust Tunnel (`cloudflared`) — *Chosen*
Run `cloudflared` as a sidecar container inside the Docker network, establishing an outbound-only QUIC/HTTP2 tunnel to Cloudflare's edge.

- **Pros:** Requires zero inbound firewall rules; hides origin IP; terminates TLS at Cloudflare's edge; cloud-agnostic; free tier covers standard web traffic.
- **Cons:** Introduces a hard runtime dependency on Cloudflare's edge network; requires DNS to be managed by Cloudflare; adds one extra network hop.


### Option 2: Direct Public IP + Caddy/Traefik Reverse Proxy
Open ports `80` and `443` in OCI Security Lists and Ubuntu `iptables`, pointing DNS directly to the VM's public IP.

- **Pros:** No third-party edge dependency; lowest possible latency.
- **Cons:** Exposes origin IP directly to internet scanners; requires maintaining both OCI Security Lists and host `iptables` rules; ties DNS records to ephemeral/reserved OCI IPs.


### Option 3: OCI Flexible Load Balancer + Let's Encrypt
Place an OCI Load Balancer in the public subnet terminating TLS and forwarding to the compute instance.
- **Pros:** Native OCI integration; supports multiple backend VMs cleanly.
- **Cons:** Adds cloud-specific lock-in; requires managing TLS certificates in OCI Certificates or manually; Always Free Load Balancer is capped at 10 Mbps bandwidth.


## Consequences
#### Positive
- All inbound web ports remain closed at both the VCN Security List and host `iptables` layers.
- Migrating the compute layer to another cloud provider requires zero changes to DNS or ingress routing.

#### Negative
- Cloudflare becomes a single point of failure for public ingress; any Cloudflare edge outage makes the app unreachable.
- Non-HTTP/S protocols (e.g., raw TCP databases) require Cloudflare Access client software (`cloudflared access`) rather than standard connections.


## Residual Risk
Compromise of the `TUNNEL_TOKEN` allows an attacker to hijack traffic routing for the tunnel.
