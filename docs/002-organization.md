# ADR-002: Organization and Account Structure

## Status
Accepted

## Context

Before any infra or IAM work can happen, there needs to be an actual account structure to build on top of. Right now that structure doesn't exist: there's just a single AWS account being used for everything, with no org boundary, no OU, and no real separation between "the account that controls everything" and "the account where work actually happens."

That's a problem for a few reasons:

- Without an Organization, there's no clean way to create new accounts programmatically or apply policies to all of them.
- Without a management account, there's no single place root-level operations (billing, account creation) can be trusted to happen from.
- Dumping every account directly under the org root doesn't scale. Even with one account today, the structure needs to already assume more will show up (one per project, split across dev/prod eventually).
- Nothing currently exposes the resulting account ID anywhere, so anything downstream that needs to reference the new account (IAM, infra modules, cross-account roles) has no clean way to look it up.

The account structure needs to be set up once, correctly, so account sprawl and cross-account access later don't turn into a mess.

## Decision

### 1. Create the Organization

The AWS Organization is created using the account that's already authenticated at the time of setup. That account becomes the **management account**, the head of the org.

The management account is granted full control over every account inside the organization (full feature set, set explicitly in the org resource definition, not left as the default "consolidated billing only" mode). This allows org-wide policies and centralized account management to actually work later.

### 2. Create an Organizational Unit under the Org's root

A single OU is created inside the org, attached to the **root** of the organization, not the org resource itself. All accounts, without exception, live inside this OU. Nothing is created directly under the org root beyond the management account and the OU.

For now there's only one account and one environment, so the OU is effectively holding a single member. That's intentional: the OU is the container for everything going forward (dev, prod, one account per project) even though it's underpopulated today. Structuring it this way now avoids a migration later when a second account shows up.

### 3. Create a dedicated infra account

A dedicated **infra account** is created inside the OU to hold all compute and networking infrastructure. This keeps workload resources out of the management account entirely, which should never run application infrastructure directly.

The work account's ID is exported as an output. Anything downstream (IAM role trust policies, infra modules that need to target the account, cross-account references) needs a reliable way to pick this up without hardcoding it or looking it up manually.

## Consequences

#### Positive
- The org now has a real root, a management account with full control, and a clean OU boundary; nothing needs to be re-architected when a second or third account gets added later.
- SCPs and org-wide policy can be applied at the OU level going forward instead of per-account.
- The exported infra account ID means other modules and configs can reference it directly instead of relying on someone pasting an account ID into a variable by hand.
- The management account stays purely administrative, no workload infrastructure ever runs there.

#### Negative
- Granting the management account full control over every member account is powerful and needs to be treated carefully; anyone with access to it effectively has access to everything underneath it.
- The OU currently holds a single account, so its real value (grouping, shared policy) isn't visible yet. It's a bet on future growth, not a solved problem today.


## Alternatives Considered
- **Skip the OU, put accounts directly under org root**: rejected, works fine with one account but breaks the moment a second one shows up; no reason to avoid the OU now.

- **Consolidated billing only, no full-control management account**: rejected, blocks SCPs and any centralized account management later, which is the whole point of setting up an Organization in the first place.

- **One account for everything (skip the dedicated infra account)**: rejected, mixes management/org-level access with workload infrastructure in the same account, which is exactly the blast radius problem this structure is meant to avoid.