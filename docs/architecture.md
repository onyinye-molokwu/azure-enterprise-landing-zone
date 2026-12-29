# Azure Enterprise Landing Zone Architecture

```mermaid
flowchart TB
    subgraph Azure["Azure Subscription"]
        subgraph Governance["Security and Governance"]
            POLICY["Azure Policy<br/>Allowed Locations<br/>Deny Public IPs"]
            RBAC["Azure RBAC<br/>Reader Role"]
            ID["User-Assigned<br/>Managed Identity"]
            ID --> RBAC
        end

        subgraph HUB["Hub Resource Group"]
            HV["Hub VNet<br/>10.0.0.0/16"]
            HS["Shared Services Subnet<br/>10.0.1.0/24"]
            HNSG["Hub NSG"]
            LAW["Log Analytics Workspace"]
            HV --> HS
            HNSG --- HS
        end

        subgraph PROD["Production Resource Group"]
            PV["Production VNet<br/>10.1.0.0/16"]
            PS["Production Subnet<br/>10.1.1.0/24"]
            PNSG["Production NSG"]
            PV --> PS
            PNSG --- PS
        end

        subgraph DEV["Development Resource Group"]
            DV["Development VNet<br/>10.2.0.0/16"]
            DS["Development Subnet<br/>10.2.1.0/24"]
            DNSG["Development NSG"]
            DV --> DS
            DNSG --- DS
        end

        HV <-->|VNet Peering| PV
        HV <-->|VNet Peering| DV

        POLICY -.-> HUB
        POLICY -.-> PROD
        POLICY -.-> DEV

        RBAC -.-> HUB
        RBAC -.-> PROD
        RBAC -.-> DEV

        LOGS["Subscription Activity Logs"] --> LAW
    end

    GIT["GitHub Repository"] --> CI["GitHub Actions CI"]
    CI --> CHECK["Format and Validate"]
    TF["Terraform CLI"] --> Azure

    classDef network fill:#0078d4,color:#fff,stroke:#005a9e
    classDef security fill:#7030a0,color:#fff
    classDef monitoring fill:#107c10,color:#fff
    classDef automation fill:#333,color:#fff

    class HV,PV,DV,HS,PS,DS network
    class POLICY,RBAC,ID,HNSG,PNSG,DNSG security
    class LAW,LOGS monitoring
    class GIT,CI,CHECK,TF automation
