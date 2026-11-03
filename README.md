# HomeLab

**HomeLab** is a modular, multi-cloud Infrastructure-as-Code (IaC) foundation built with Terraform. Originally created as an AWS base layer, HomeLab has evolved into a multi-provider cloud lab designed to support development environments, infrastructure experiments, and scalable workloads across multiple cloud ecosystems.

---

## Architecture Overview

HomeLab separates cloud providers into isolated, modular workspaces while maintaining consistent Terraform conventions, state management practices, and security baselines across all environments.

| Provider | Role in HomeLab | Primary Use Cases | Status |
| :--- | :--- | :--- | :--- |
| **AWS** | Core & Production Base | Production-grade workloads, managed services, core networking | Active |
| **OCI** | Dev & Lab Base | Always-on development environments, sandbox testing, low-cost compute | Active |
| **GCP / Azure** | Future Expansion | Specialized workloads, cross-cloud experiments | Planned |

---

## Repository Structure

```text
HomeLab/ 
├── providers/                 
│   ├── aws/
│   │   ├── docs/
│   │   ├── global/
│   │   └── infra/
│   │       ├── compute/
│   │       ├── database/
│   │       └── networking/
│   └── oci/
│       ├── docs/
│       └── infra/
│           ├── compute/
│           ├── database/
│           └── networking/
├── .env
├── .gitignore
├── docker-compose.localstack.yml
├── docker-compose.ministack.yml
└── README.md
```

---

## Prerequisites

Before deploying infrastructure, ensure you have the following installed and configured:

* **Terraform** (`>= 1.6.0`)
* **AWS CLI** (`v2+`) — configured via `aws configure` or SSO
* **OCI CLI** (`v3+`) — configured via `oci setup config` with API signing keys

---

## Getting Started

### 1. Clone the Repository

```bash
git clone [https://github.com/](https://github.com/)<your-username>/HomeLab.git
cd HomeLab
```

### 2. Deploy to OCI (Dev Base)

```bash
cd providers/oracle/infra

# Copy the example variables file and fill in your tenancy/compartment OCIDs
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform plan
terraform apply
```

### 3. Deploy to AWS (Core Base)

```bash
cd providers/aws/infra

# Copy the example variables file and configure your region/settings
cp terraform.tfvars.example terraform.tfvars

terraform init
terraform plan
terraform apply
```

---

## Conventions & Best Practices

* **Provider Isolation:** AWS and OCI configurations maintain separate state files and directory trees so changes in one cloud cannot unintentionally impact the other.
* **Secrets Management:** Never commit `.tfvars` files, API keys, or `.tfstate` files. All sensitive inputs should be passed via environment variables (`TF_VAR_*`) or a secrets manager.
* **Remote State:** Use encrypted remote backends (e.g., AWS S3 + DynamoDB locking, or OCI Object Storage with S3-compatible backend) for any shared or long-lived environments.
* **Documentation:** Major structural or provider changes must be recorded as an Architecture Decision Record under `docs/adr/`.
---
