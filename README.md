# Azure Enterprise Landing Zone

![Azure](https://img.shields.io/badge/Microsoft_Azure-0078D4?logo=microsoftazure&logoColor=white)
![Terraform](https://img.shields.io/badge/Terraform-7B42BC?logo=terraform&logoColor=white)
![GitHub Actions](https://github.com/onyinye-molokwu/azure-enterprise-landing-zone/actions/workflows/terraform.yml/badge.svg)
![Infrastructure](https://img.shields.io/badge/Terraform_Resources-31-success)

## Project Overview

Designed and deployed an enterprise-inspired Azure Landing Zone using modular Terraform, hub-and-spoke networking, security governance, role-based access control, centralized monitoring, and automated infrastructure validation.

This project demonstrates a secure, scalable, repeatable cloud infrastructure foundation for enterprise workload deployment.

## Business Objective

Organizations migrating to Azure require a standardized cloud foundation that addresses network segmentation, security, governance, access management, and operational visibility.

This project addresses these requirements through Infrastructure as Code, reducing manual configuration and improving infrastructure consistency.

## Architecture

```mermaid
flowchart TB
    GH["GitHub Repository"] --> CI["GitHub Actions CI"]
    CI --> VALIDATE["Terraform Format and Validate"]
    TF["Terraform CLI"] --> AZ

    subgraph AZ["Azure Subscription"]
        subgraph HUB["Hub Environment"]
            HV["Hub VNet - 10.0.0.0/16"]
            HS["Shared Services Subnet"]
            HN["Network Security Group"]
            LAW["Log Analytics Workspace"]
            HV --> HS
            HN --- HS
        end

        subgraph PROD["Production Environment"]
            PV["Production VNet - 10.1.0.0/16"]
            PS["Production Subnet"]
            PN["Network Security Group"]
            PV --> PS
            PN --- PS
        end

        subgraph DEV["Development Environment"]
            DV["Development VNet - 10.2.0.0/16"]
            DS["Development Subnet"]
            DN["Network Security Group"]
            DV --> DS
            DN --- DS
        end

        HV <-->|VNet Peering| PV
        HV <-->|VNet Peering| DV

        POLICY["Azure Policy"] -.-> HUB
        POLICY -.-> PROD
        POLICY -.-> DEV

        MI["Managed Identity"] --> RBAC["Azure RBAC"]
        RBAC -.-> HUB
        RBAC -.-> PROD
        RBAC -.-> DEV

        LOG["Subscription Activity Logs"] --> LAW
    end

    classDef network fill:#0078d4,color:#fff
    classDef security fill:#7030a0,color:#fff
    classDef monitoring fill:#107c10,color:#fff
    classDef automation fill:#333,color:#fff

    class HV,PV,DV,HS,PS,DS network
    class POLICY,MI,RBAC,HN,PN,DN security
    class LAW,LOG monitoring
    class GH,CI,VALIDATE,TF automation
```

## Key Features

- Modular and reusable Terraform infrastructure.
- Hub-and-spoke network architecture.
- Separate production and development environments.
- Bidirectional virtual network peering.
- Subnet-level network security controls.
- Azure Policy enforcement.
- Managed identity and scoped RBAC permissions.
- Centralized Azure activity logging.
- Automated Terraform validation using GitHub Actions.
- Consistent resource tagging and cost-conscious design.

## Technology Stack

| Technology | Purpose |
|---|---|
| Microsoft Azure | Cloud infrastructure platform |
| Terraform | Infrastructure as Code |
| Azure Virtual Network | Network segmentation |
| VNet Peering | Private network connectivity |
| Network Security Groups | Network traffic filtering |
| Azure Policy | Governance and compliance |
| Azure RBAC | Access management |
| Managed Identity | Azure-native identity |
| Azure Monitor | Operational visibility |
| Log Analytics | Centralized logging |
| GitHub Actions | Continuous integration |
| Azure CLI | Infrastructure verification |
| Git | Version control |

## Network Design

| Environment | Resource Group | Address Space | Subnet |
|---|---|---|---|
| Hub | rg-lz-hub | 10.0.0.0/16 | 10.0.1.0/24 |
| Production | rg-lz-prod | 10.1.0.0/16 | 10.1.1.0/24 |
| Development | rg-lz-dev | 10.2.0.0/16 | 10.2.1.0/24 |

The hub provides a foundation for shared services. Production and development environments are separated into dedicated spoke networks.

## Security and Governance

### Network Security

- Dedicated Network Security Groups for each environment.
- Explicit denial of inbound internet traffic.
- NSG associations applied to all three subnets.
- Private hub-to-spoke network peering.

### Azure Policy

Two built-in Azure policies are assigned to each resource group:

- Allowed Locations: restricts resource deployment to East US.
- Not Allowed Resource Types: prevents public IP address resource creation.

### Identity and Access Management

- User-assigned managed identity.
- Reader role assignments scoped to each landing zone resource group.
- Least-privilege access design.
- No hardcoded authentication credentials.

## Monitoring and Observability

A centralized Log Analytics workspace receives Azure subscription activity logs through diagnostic settings.

Configured log categories:

- Administrative
- Security
- Policy
- Alert

The workspace uses a 30-day retention period and a daily ingestion quota to help control operational costs.

## Infrastructure Inventory

| Terraform-managed Resource | Quantity |
|---|---:|
| Resource Groups | 3 |
| Virtual Networks | 3 |
| Subnets | 3 |
| Network Security Groups | 3 |
| NSG Associations | 3 |
| Virtual Network Peerings | 4 |
| Azure Policy Assignments | 6 |
| Managed Identity | 1 |
| RBAC Role Assignments | 3 |
| Log Analytics Workspace | 1 |
| Diagnostic Setting | 1 |
| **Total** | **31** |

## Repository Structure

```text
azure-enterprise-landing-zone/
├── .github/
│   └── workflows/
│       └── terraform.yml
├── docs/
│   ├── architecture.md
│   └── evidence/
├── modules/
│   ├── networking/
│   ├── governance/
│   └── monitoring/
├── main.tf
├── providers.tf
├── variables.tf
├── outputs.tf
├── terraform.tfvars.example
├── .terraform.lock.hcl
├── .gitignore
└── README.md
```

## Deployment Instructions

### Prerequisites

- Active Azure subscription.
- Azure CLI.
- Terraform 1.6 or later.
- Git.
- Appropriate Azure resource, policy, RBAC and diagnostic setting permissions.

### Clone the Repository

```bash
git clone https://github.com/onyinye-molokwu/azure-enterprise-landing-zone.git
cd azure-enterprise-landing-zone
```

### Authenticate to Azure

```bash
az login

export TF_VAR_subscription_id="$(az account show --query id -o tsv)"
```

### Initialize and Validate

```bash
terraform init
terraform fmt -recursive
terraform validate
```

### Plan and Deploy

```bash
terraform plan -out=tfplan
terraform apply -parallelism=1 tfplan
```

### Verify Infrastructure

```bash
terraform state list
terraform plan -detailed-exitcode
```

## Deployment Results

The infrastructure was successfully deployed and validated.

| Validation | Result |
|---|---|
| Terraform configuration validation | Passed |
| Infrastructure deployment | Successful |
| Terraform-managed resources | 31 |
| Hub-to-production peering | Connected |
| Hub-to-development peering | Connected |
| Post-deployment configuration drift | None detected |

### Terraform Idempotency

A post-deployment Terraform plan returned:

```text
No changes. Your infrastructure matches the configuration.

Terraform has compared your real infrastructure against
your configuration and found no differences, so no
changes are needed.
```

This demonstrates that the deployed infrastructure matched the desired Terraform configuration at the time of validation.

## Continuous Integration

GitHub Actions provides automated infrastructure quality checks.

The workflow is triggered by pushes to the main branch, pull requests, and manual execution.

Pipeline stages:

1. Checkout repository.
2. Install Terraform.
3. Check Terraform formatting.
4. Initialize Terraform providers and modules.
5. Validate Terraform configuration.

The CI workflow does not require Azure credentials or automatically deploy infrastructure.

## Deployment Evidence

- [Terraform-managed resources](docs/evidence/deployed-resources.txt)
- [Terraform validation results](docs/evidence/terraform-validation.txt)
- [Virtual network peering status](docs/evidence/peering-status.txt)

## Cost Optimization

The project uses a lightweight architecture to demonstrate enterprise cloud engineering concepts while minimizing Azure consumption costs.

Expensive components such as Azure Firewall, Azure Bastion, VPN Gateway, and dedicated virtual machines are excluded from the lab.

### Resource Cleanup

To remove the deployed infrastructure:

```bash
terraform destroy
```

Review the destruction plan before approving.

## Design Limitations and Future Enhancements

This is a single-subscription, lab-scale implementation inspired by enterprise Azure Landing Zone architecture.

Potential production enhancements include:

- Azure management group hierarchy.
- Dedicated workload subscriptions.
- Azure Firewall and centralized traffic inspection.
- Private endpoints and centralized DNS.
- Remote Terraform state using Azure Storage.
- Automated deployment using GitHub Actions and Azure OIDC.
- Azure Monitor alerts and workload-level monitoring.
- End-to-end network connectivity testing.
- Additional compliance and security policies.

The current implementation validates network peering status rather than actual workload traffic. The managed identity demonstrates scoped RBAC but is not attached to a workload.

## Skills Demonstrated

- Azure Cloud Engineering
- Infrastructure as Code
- Modular Terraform Development
- Hub-and-Spoke Network Architecture
- Cloud Security and Governance
- Identity and Access Management
- Azure Monitoring and Observability
- GitHub Actions Automation
- Infrastructure Troubleshooting
- Cost Optimization
- Technical Documentation

## Author

**Onyinye Frances Molokwu**

Cloud Engineering | Linux Systems Administration | Infrastructure as Code

[GitHub Profile](https://github.com/onyinye-molokwu)

---

## Visual Deployment Evidence

### 1. Azure Resource Groups
Dedicated resource groups for hub, production and development environments.

![Resource Groups](docs/screenshots/01-resource-groups.png)

### 2. Virtual Networks
Three dedicated virtual networks supporting network segmentation.

![Virtual Networks](docs/screenshots/02-virtual-networks.png)

### 3. Hub-and-Spoke Network Peering
Connected virtual network peerings between the hub and spoke environments.

![VNet Peering](docs/screenshots/03-vnet-peering.png)

### 4. Network Security
Explicit inbound internet traffic restrictions using Network Security Groups.

![Network Security](docs/screenshots/04-network-security.png)

### 5. Azure Policy and Governance
Resource location restrictions and public IP creation prevention.

![Azure Policy](docs/screenshots/05-azure-policy.png)

### 6. Managed Identity and RBAC
Scoped Reader permissions across the landing zone resource groups.

![Managed Identity](docs/screenshots/06-managed-identity-rbac.png)

### 7. Centralized Monitoring
Azure Log Analytics workspace for centralized operational visibility.

![Log Analytics](docs/screenshots/07-log-analytics.png)

### 8. Diagnostic Settings
Subscription activity logging configured to use the centralized workspace.

![Diagnostic Settings](docs/screenshots/08-diagnostic-settings.png)

### 9. GitHub Actions
Automated Terraform formatting and configuration validation.

![GitHub Actions](docs/screenshots/09-github-actions.png)

### 10. Terraform Deployment Validation
Post-deployment validation confirming zero detected configuration drift.

![Terraform Validation](docs/screenshots/10-terraform-validation.png)

