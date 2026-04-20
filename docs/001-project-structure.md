# ADR-001: Project Structure

## Status
Accepted

## Context
As the work is projected to grow, everything (org/account management, IAM, networking, compute) being dumped into a single working directory with a single state file is clearly bad practice:

- Changes to networking (eg. a subnet) require planning against the same state as identity/org-level stuff (account creation). That's a scary blast radius for something as "small" as a subnet change.
- No clear separation of concerns which means onboarding a new engineer requires understanding the entire stack before touching anything.

A harder line is needed between "who this org is and what can act on its behalf" (org layer) and "what runs in this organized cloud" (infra layer), along with a way to iterate locally without every experiment touching the AWS console.


## Decision

The project is split into two top-level working directories, each with its own state and lifecycle:

### 1. `global/`: Identity Infrastructure

This is where anything related to "who the org is" lives:

- AWS Organizations setup, OUs, and creation of new infra/member accounts
- The management account and anything tied to it
- IAM: IAM group definitions, Identity Center (SSO) for how humans actually log in and SCPS.

The reasoning here: this stuff changes rarely, is high-blast-radius when it does change, and shouldn't be coupled to the day-to-day churn of networking or compute changes. A broken subnet should never be able to take down how people authenticate.


### 2. `infra/`: Compute & Networking

This handles the actual workload infrastructure: VPCs, subnet configuration, NACLs, and (over time) compute. This is where the majority of day-to-day changes will happen, so it's kept isolated from `global/` on purpose.

As the project scales, the plan is to pull common patterns out into a shared modules directory and split individual projects into their own isolated directories inside `infra/`, rather than one flat working directory for everything. That's not happening on day one (no point over-engineering module boundaries), but the split above is what makes that refactor possible later without touching `global/` at all.


### 3. Local dev via LocalStack

In addition, a `docker-compose` setup for LocalStack is being introduced to simulate AWS locally instead of testing changes against the real account. Concretely:

- LocalStack provides a local AWS-compatible endpoint to `apply` against
- This means an entire change can be planned, applied, watched to blow up, and reset, without ever touching the AWS console or a real account

This isn't a total replacement for a real dev AWS account, but for the day-to-day "does this HCL even work" loop it removes almost all of the risk and cost of testing against prod-adjacent infrastructure.



## Consequences

#### Positive
- Blast radius is meaningfully reduced: a bad `infra/` change can't touch org/IAM, and vice versa.
- Two people can work in parallel without stepping on each other's state.
- New collaborators can be productive in `infra/` without needing to understand account/org bootstrapping at all.
- LocalStack means most iteration happens with zero AWS cost and zero risk of touching real resources.

#### Negative
- Two state files means two places to keep credentials, backends, and CI wiring straight, slightly more setup overhead than one monolith.
- LocalStack doesn't fully emulate every service (Organizations/Identity Center especially), so `global/` changes will still need to be validated against a real sandbox account before they hit prod.
- The "eventually modularize `infra/` plan is intentionally vague right now, to be revisited once there's a second real project living in there and it's clearer what's actually shared vs. one-off.



## Alternatives Considered

- **Single directory, single state**: rejected, this is what we're moving away from; too much shared blast radius as we scale.
- **Per-service directories from day one** (e.g. splitting `infra/` into sub-projects immediately): rejected for now, premature, we don't have enough distinct workloads yet to know where the real boundaries should be.
- **Testing directly against a shared AWS sandbox account instead of LocalStack**: still useful for `global/` validation, but doesn't solve the "fast, free, throwaway" iteration loop we need for day-to-day `infra/` work.
