# NEXUS 5G Telco — Infrastructure Deployment Guide (Terraform, Docker & Kubernetes Infra)

An enterprise step-by-step guide to provision the **3-tier Microsoft Azure infrastructure** (`dev`, `qa`, `prod`) using modular **Terraform (`hashicorp/azurerm` v5.16.0)**, plus cloud infrastructure setup for **Docker (ACR/ECR)** and **Kubernetes (Azure AKS / AWS EKS)**.

---

## 1. Enterprise Infrastructure HLD (Pipeline Stages & Cloud Provisioning)

![Infrastructure Enterprise HLD](./docs/diagrams/infra-hld.png)

*Editable Mermaid Source: [docs/diagrams/infra-hld.mmd](./docs/diagrams/infra-hld.mmd)*

---

## 2. Enterprise Terraform Module LLD (Parent Call Graph & `data` Lookups)

![Infrastructure Enterprise LLD](./docs/diagrams/infra-lld.png)

*Editable Mermaid Source: [docs/diagrams/infra-lld.mmd](./docs/diagrams/infra-lld.mmd)*

### Environment Network & Compute Matrix

| Tier | Subnet CIDR | VM Name | Private IP | Public IP Name | Allowed Inbound Ports (NSG) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Frontend** | `10.10.1.0/24` | `vm-telco-frontend-dev` | `10.10.1.10` | `pip-telco-frontend-dev` | `22` (SSH), `80` (HTTP), `443` (HTTPS) |
| **Backend** | `10.10.2.0/24` | `vm-telco-backend-dev` | `10.10.2.10` | `pip-telco-backend-dev` | `22` (SSH), `8000` (from `10.10.1.0/24` only) |
| **Database** | `10.10.3.0/24` | `vm-telco-database-dev` | `10.10.3.10` | `pip-telco-database-dev` | `22` (SSH), `5432` (from `10.10.2.0/24` only) |

*(QA uses `10.20.x.0/24` in `RG-qa`; Prod uses `10.30.x.0/24` in `RG-prod`. One environment uses 6 vCPUs out of a 10-vCPU quota in `centralindia`.)*

---

## 3. Prerequisites by Infrastructure Track

| Track | Tools & Permissions Required Before Starting |
| :--- | :--- |
| **Track 1A: VM Pipeline (ADO)** | `az` CLI, `Telco_Agent` Online with Terraform `1.11.1+`, ADO Terraform Extension (`ms-devlabs.custom-terraform-tasks`), `prashant-dev-sc` ARM Connection |
| **Track 1B: Direct Local Terraform** | `az` CLI (`az login`), local Terraform `1.11.1+`, Subscription Contributor permission (no Agent needed) |
| **Track 2: Docker (Local / Cloud Registry)** | Docker Desktop / Engine + Compose v2; for cloud push: Azure ACR (`az` CLI) or AWS ECR (`aws` CLI) |
| **Track 3: Kubernetes Cluster** | **Azure AKS:** `az` CLI + `kubectl` + ACR; **AWS EKS:** `aws` CLI + `eksctl` + `kubectl` + ECR + `aws-ebs-csi-driver` |

---

## Track 1A: Automated Azure DevOps Pipeline (`Telco_Agent` Required)

> **What you skip:** With Track 1A, you do **not** run `terraform init`, `plan`, or `apply` on your local machine — `Telco_Agent` executes all three stages inside Azure DevOps using `prashant-dev-sc`.

### Step 1: Verify Azure CLI & Quota
```powershell
az login
az account show
az vm list-usage -l centralindia -o table
```

### Step 2: Create Terraform Remote State Storage (One Time Only)
```powershell
cd "c:\MY_LAB\telco project"
.\scripts\bootstrap-azure-backend.ps1
```
Expected output: `Azure Terraform backend ready: rg-tfstate-telco / aq01sa2 / aqlog`.

### Step 3: Verify Azure DevOps Prerequisites
1. Self-hosted agent **`Telco_Agent`** is **Online** with **Terraform CLI (`1.11.1+`)**.
2. **Terraform** extension (`ms-devlabs.custom-terraform-tasks`) is installed in your ADO Organization.
3. ARM Service Connection **`prashant-dev-sc`** exists with subscription access.

### Step 4: Push `telco-projec` Repository (Repo 1)
*(When creating `telco-projec` in Azure DevOps, **uncheck "Add a README"** and keep **".gitignore: None"**.)*
```powershell
cd "c:\MY_LAB\telco project"
git init
git add .
git commit -m "Add NEXUS 5G 3-tier Terraform infrastructure"
git branch -M main
git remote add origin https://docker-aks-azure-services@dev.azure.com/docker-aks-azure-services/infra_lab/_git/telco-projec
git push -u origin main
```

### Step 5: Create & Run Infrastructure Pipeline (`pipelines/infra-dev.yml`)
1. Go to **Azure DevOps -> Pipelines -> New pipeline -> Azure Repos Git -> `telco-projec`**.
2. Choose **Existing Azure Pipelines YAML file** -> **`/pipelines/infra-dev.yml`** -> **Continue -> Run**.
3. Confirm all 3 stages succeed (`Validate` -> `Plan` `20` to add -> `Apply`).
   *(Use `/pipelines/infra-qa.yml` for QA and `/pipelines/infra-prod.yml` for Production.)*

### Step 6: Retrieve VM Public IPs
```powershell
az vm list -d -g RG-dev --query "[].{VM:name, PrivateIP:privateIps, PublicIP:publicIps}" -o table
```

### Step 7: Create the 3 SSH Service Connections (Only Needed for Pipeline App Deploys)
*Skip this step if you deploy Database, Backend, and Frontend manually via SSH (Track 1B).*

Go to **Project Settings -> Service connections -> New service connection -> SSH**, set Port `22`, Username `azureadmin`, Password `Telco@9113#Dev` (`Telco@9113#Qa1` for QA, `Telco@9113#Prod` for Prod), check **Grant access permission to all pipelines**, and create:
1. **`telco-database-ssh-sc`** -> `<Public IP of vm-telco-database-dev>`
2. **`telco-backend-ssh-sc`** -> `<Public IP of vm-telco-backend-dev>`
3. **`telco-frontend-ssh-sc`** -> `<Public IP of vm-telco-frontend-dev>`

---

## Track 1B: Direct Local Terraform CLI (No Agent Needed)

> **What you skip:** Running Terraform directly from your workstation after `az login` means you **do not** need `Telco_Agent`, Azure DevOps Pipelines, the Terraform ADO Extension, or `prashant-dev-sc`.

1. **Step 1:** Sign in and bootstrap remote state once:
   ```powershell
   az login
   cd "c:\MY_LAB\telco project"
   .\scripts\bootstrap-azure-backend.ps1
   ```
2. **Step 2:** Provision directly from `environment/dev` (or `qa` / `prod`):
   ```powershell
   cd "c:\MY_LAB\telco project\environment\dev"
   terraform init
   terraform validate
   terraform plan -var-file="dev.tfvars"
   terraform apply -var-file="dev.tfvars"
   ```
3. **Step 3:** Print created VM IPs:
   ```powershell
   az vm list -d -g RG-dev --query "[].{VM:name, PrivateIP:privateIps, PublicIP:publicIps}" -o table
   ```

---

## Track 2 & Track 3 Infrastructure: Docker Registries & Kubernetes (Azure AKS vs. AWS EKS)

![NEXUS 5G Azure AKS Deployment Flow](../docs/diagrams/kubernetes-aks-flow.png)

*(Use this section to provision Azure ACR + AKS or AWS ECR + EKS infrastructure for the repository's `docker/` Compose and `kubernetes/` AKS manifests — the `.tf` modules target the Track 1 3-VM architecture.)*

### Cloud Infrastructure Equivalency (Azure vs. AWS)

| Resource Purpose | Azure (Built-In VMs / AKS Option) | AWS Equivalent (EC2 / EKS Option) |
| :--- | :--- | :--- |
| **Virtual Network** | `vnet-telco-dev` (`10.10.0.0/16`) + 3 Subnets | Amazon VPC (`10.10.0.0/16`) + Public/Private Subnets |
| **Firewall / Access** | 3 Azure NSGs (`22, 80, 443`, `8000`, `5432`) | AWS Security Groups + Network ACLs |
| **Terraform State** | Azure Blob (`rg-tfstate-telco / aq01sa2 / aqlog`) | Amazon S3 Bucket + DynamoDB State Lock Table |
| **Container Registry** | Azure Container Registry (**ACR**) | Amazon Elastic Container Registry (**ECR**) |
| **Managed Kubernetes** | Azure Kubernetes Service (**AKS**) | Amazon Elastic Kubernetes Service (**EKS**) |
| **Persistent Disks (DB)** | Azure Managed Disks (`managed-csi`) | Amazon EBS Volumes (`aws-ebs-csi-driver` / `gp3`) |
| **External Load Balancer** | Azure Standard Load Balancer (`:80`) | AWS Network Load Balancer / ALB Ingress (`:80`) |

### Step-by-Step: Provision Kubernetes Cluster + Registry

#### Option A: Microsoft Azure (ACR + AKS)
1. **Step 1 — Create Resource Group & Container Registry:**
   ```bash
   az group create --name RG-aks-dev --location centralindia
   az acr create --resource-group RG-aks-dev --name nexustelcoacr --sku Basic
   ```
2. **Step 2 — Create AKS Cluster Attached to ACR:**
   ```bash
   az aks create \
     --resource-group RG-aks-dev \
     --name aks-nexus5g-dev \
     --node-count 2 \
     --node-vm-size Standard_B2s \
     --attach-acr nexustelcoacr \
     --generate-ssh-keys
   ```
3. **Step 3 — Fetch `kubectl` Credentials & Deploy `kubernetes/` Manifests:**
   ```bash
   az aks get-credentials --resource-group RG-aks-dev --name aks-nexus5g-dev
   kubectl get nodes
   kubectl apply -k ../kubernetes/
   ```

#### Option B: Amazon Web Services (ECR + EKS)
1. **Step 1 — Create ECR Repositories (Database, Backend & Frontend):**
   ```bash
   aws ecr create-repository --repository-name nexus5g-database --region ap-south-1
   aws ecr create-repository --repository-name nexus5g-backend --region ap-south-1
   aws ecr create-repository --repository-name nexus5g-frontend --region ap-south-1
   ```
2. **Step 2 — Create EKS Cluster & Enable EBS Storage Driver with IAM Role (Needed for PostgreSQL PVC):**
   ```bash
   eksctl create cluster --name eks-nexus5g-dev --region ap-south-1 --nodegroup-name workers --node-type t3.medium --nodes 2
   eksctl utils associate-iam-oidc-provider --cluster eks-nexus5g-dev --region ap-south-1 --approve
   eksctl create iamserviceaccount \
     --name ebs-csi-controller-sa \
     --namespace kube-system \
     --cluster eks-nexus5g-dev \
     --region ap-south-1 \
     --role-name AmazonEKS_EBS_CSI_DriverRole \
     --attach-policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy \
     --approve
   eksctl create addon --name aws-ebs-csi-driver \
     --cluster eks-nexus5g-dev \
     --region ap-south-1 \
     --service-account-role-arn arn:aws:iam::<AWS_ACCOUNT_ID>:role/AmazonEKS_EBS_CSI_DriverRole \
     --force
   ```
3. **Step 3 — Fetch `kubectl` Credentials & Verify:**
   ```bash
   aws eks update-kubeconfig --region ap-south-1 --name eks-nexus5g-dev
   kubectl get nodes
   ```

---

## Next Step: Deploy Database -> Backend -> Frontend
1. Database -> [../database/README.md](../database/README.md)
2. Backend API -> [../backend/README.md](../backend/README.md)
3. Frontend UI Dashboard -> [../frontend/README.md](../frontend/README.md)
