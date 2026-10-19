# ADR-003: VPC and Core Networking Structure

## Status
Accepted

## Context

`infra/` handles all compute and networking, but before either of those can exist there needs to be actual networking to run on top of. Nothing currently exists: no VPC, no subnets, no routing, no gateway. This is the foundational layer everything else in `infra/` will sit on.

A few things need to be decided up front rather than patched in later:

- How traffic gets in and out of the VPC at all.
- Whether NAT is needed on day one, or whether it can be deferred without blocking anything.

Getting this wrong early is expensive to unwind later (re-IP-ing subnets, re-attaching route tables to live resources), so the goal here is a structure that's minimal but not naive: enough to get one project running publicly, with an obvious path to grow into multi-AZ and private egress later without a rewrite.


## Decision

### 1. VPC

A new, dedicated VPC is created for this project. Nothing shared, nothing inherited from elsewhere.


### 2. Subnets

One public subnet and one private subnet are created, placed in different AZs. This is a single set for now, not multi-AZ redundancy; that's explicitly deferred for dev but this will be revised for production (where there are availability requirements that justifies it).


### 3. NACLs

The default NACL (the one AWS auto-generates for every subnet) is used rather than a custom one. Reasoning:

- It's provisioned automatically the moment a subnet exists, so there's no extra resource to manage.
- It allows all traffic in and out by default, which matches what's actually wanted right now (security is being enforced at the security group layer, not the NACL layer).
- It's automatically applied to every subnet in the VPC without needing to be wired up manually.

Any future change to NACL behavior needs to target the `default_nacl` resource specifically, not a plain `nacl` resource, since a plain NACL resource would create a second, unused NACL rather than modifying the one actually attached to the subnets.


### 4. Internet Gateway

An IGW is attached to the VPC to act as the entry/exit point for the public subnet. It's a router, not a server: it takes the first usable host in the VPC's CIDR (`10.0.0.1` for a `/16`), with DNS taking the second host. Because it isn't a server, it doesn't get an IP address of its own.


### 5. Public IP assignment (`map_public_ip_on_launch`)

The public subnet has the option to auto-assign a public IP to everything launched in it. That setting is turned **off**. Auto-assigning public IPs to every resource in the subnet is fine at small scale but gets expensive fast: at a hundred resources, that's a hundred public IPs, most of which don't need to be individually addressable.

Instead, public IPs are assigned intentionally:

- Elastic IPs are attached only to resources that actually need a stable public-facing address.
- Where multiple resources need to be reachable, they sit behind a load balancer and the Elastic IP goes on the load balancer instead of on each resource individually. This keeps the number of EIPs (and the cost) proportional to the number of entry points, not the number of resources.

Elastic IPs specifically are used here because they persist across restarts: if an instance behind one goes down and comes back, it keeps the same public IP rather than being handed a new one. That matters for anything public-facing where the address itself needs to stay stable.


### 6. Route Tables

Only a public route table exists right now, routing the public subnet's traffic to the IGW. This is what actually makes the subnet "public" in practice, not just in naming.

A private route table (routing outbound traffic to a NAT Gateway or load balancer) is intentionally not created yet. See the NAT section below for why.

The default route table, which declares the local route (used for internal private to private communication; mimics a local switch), also remains untouched.

Note for anyone touching this later: routes are defined as repeated `route {}` blocks, not as a `routes = [{}]` list attribute.


### 7. What's intentionally skipped for now

- **NAT Gateway**: not created. Nothing in the private subnet currently needs outbound internet access; every private resource talks to something in the public subnet first, and that traffic stays on the VPC's local route rather than leaving it. NAT gets added the moment something in the private subnet genuinely needs to reach the public internet and even then, we might still opt for VPC Endpoints for the extra security they offer

- **IPv6**: not enabled yet. Left as an explicit opt-in for later rather than something bolted on now.



## Consequences

#### Positive
- Cost stays proportional to actual public-facing surface area, not to total resource count, since public IPs aren't handed out automatically.
- Elastic IPs on load balancers (rather than individual resources) keep the public-facing address space small and stable.
- The default NACL choice means one less resource to manage while still matching the desired "allow everything, enforce at security groups" posture.
- Skipping NAT for now avoids paying for a resource nothing currently needs, without blocking anything, since private-subnet resources aren't trying to reach the internet directly.

#### Negative
- The moment something in the private subnet needs outbound internet access, a NAT Gateway (and the private route table pointing to it) has to be added; this isn't a hypothetical, it's a known future step.
- Single AZ per subnet means no real resilience yet. Multi-AZ is a deliberate gap, not an oversight, but it needs to be revisited before anything here is treated as production-grade.
- Relying on the default NACL means anyone locking down traffic at the NACL level later needs to remember to modify `default_nacl`, not create a new one; this is an easy mistake for someone unfamiliar with the setup to make.
- IPv6 being off means anything that assumes dual-stack networking won't work until it's explicitly turned on.


## Alternatives Considered
- **Auto-assign public IPs on launch**: rejected, cheap to set up initially but scales cost linearly with resource count instead of with actual public entry points.
- **Custom NACL instead of the default**: rejected for now, adds a resource to manage for behavior (allow all) that's already the default; can be revisited if NACL-level rules are ever actually needed.
- **Provision a NAT Gateway now, ahead of need**: rejected, nothing in the private subnet needs outbound internet access yet, and NAT Gateways aren't free to run idle.
- **Multi-AZ from the start**: rejected for now, adds complexity and cost before there's a workload that actually requires the redundancy.