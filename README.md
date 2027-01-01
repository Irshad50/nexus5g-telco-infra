# NEXUS 5G | Telco Network Operations Platform

**NEXUS 5G** is an enterprise-grade, 3-tier **Telecom Network Operations Center (NOC)** platform designed for **Azure Virtual Machines**, **Docker Containers**, and **Kubernetes (Azure AKS & AWS EKS)** — with strict network isolation, PBKDF2-SHA256 + HS256 JWT RBAC security, and automated CI/CD quality gates.

---

## 1. Enterprise High-Level Architecture (HLD)

![NEXUS 5G Enterprise High-Level Architecture](./docs/diagrams/nexus5g-hld.png)

*Editable Mermaid Source: [docs/diagrams/nexus5g-hld.mmd](./docs/diagrams/nexus5g-hld.mmd)*

---

## 2. Enterprise Low-Level Design (LLD) & Security Boundary Flow

![NEXUS 5G Enterprise Low-Level Design](./docs/diagrams/nexus5g-lld.png)

*Editable Mermaid Source: [docs/diagrams/nexus5g-lld.mmd](./docs/diagrams/nexus5g-lld.mmd)*

### LLD Key Engineering Capabilities
- **Multi-Cluster Telemetry Model:** Tracks 42 clusters (`2,842` sites platform summary), detailed India cluster geography (`12` regions), `65` sites in Cluster A, and 3-sector RF KPIs (`ALPHA`, `BETA`, `GAMMA`: RSRP, SINR, Active Users, DL/UL Mbps, Load %).
- **Digital Twin & Infrastructure Telemetry:** Tower + shelter visual rack diagnostics (`BBU-01`, `RRU-A/B/C`, `PRI`, `Router`, `ODF`, `Switch`, `SMPS`, `Battery`), shelter environmental sensors (`HVAC`, `Fire`, `Humidity`, `Door`, `AC`), and end-to-end power chain (`Grid -> ATS -> PDB -> Rectifier -> Battery -> DC Dist.`).
- **Core & Transmission Inventory:** Monitors `4G EPC` (`MME`, `SGW`, `PGW`, `HSS`, `PCRF`), `5G Core` (`AMF`, `SMF`, `UPF`, `UDM`, `AUSF`, `NRF`), and Microwave / Fiber links.
- **Zero-Trust Subnet Isolation:** Frontend accepts `80/443`, Backend port `8000` only accepts traffic from Frontend subnet `10.10.1.0/24`, and PostgreSQL port `5432` only accepts traffic from Backend subnet `10.10.2.0/24`.

---

## 3. Implementation Stack

| Layer | Technology / Verified Implementation |
| :--- | :--- |
| **Frontend UI** | React `18.3.1`, TypeScript `5.6.3`, Vite `6.0.3`, `lucide-react`, Nginx static SPA + `/api/` reverse proxy |
| **Backend API** | Python 3, FastAPI (`>=0.115.0`), Uvicorn (`>=0.30.0`), Pydantic (`>=2.9.0`), PBKDF2-SHA256 + HS256 JWT, Pytest + HTTPX |
| **Database** | PostgreSQL 14 / 16 (`nexus5g`), `psycopg[binary]>=3.2.0`, 12 relational tables, idempotent `ON CONFLICT DO NOTHING` SQL seed |
| **Infrastructure as Code** | Terraform (`hashicorp/azurerm` v5.16.0), parent `environment/{dev,qa,prod}` + resource-wise child `modules/*` using `for_each`, nested maps, and `data` blocks |
| **Containers & Orchestration** | Local Docker Compose (`docker-compose.yml` included) + Reference Docker/Kubernetes architecture for **Azure AKS / ACR** & **AWS EKS / ECR** |
| **CI/CD & Source Control** | 4 Azure Repos (`telco-projec`, `database`, `backend`, `frontend`), 4 Azure DevOps YAML pipelines (`Telco_Agent`) |

---

## 4. Repository Map & Component Guides (4 Azure Repos)

| Repo # | Azure Repo Name | Local Folder | Pipeline YAML | Detailed Guide |
| :- | :--- | :--- | :--- | :--- |
| **1** | **`telco-projec`** | `c:\MY_LAB\telco project` | `pipelines/infra-dev.yml` (`qa`, `prod`) | [environment/README.md](environment/README.md) |
| **2** | **`database`** | `c:\MY_LAB\telco project\database` | `azure-pipelines.yml` | [database/README.md](database/README.md) |
| **3** | **`backend`** | `c:\MY_LAB\telco project\backend` | `azure-pipelines.yml` | [backend/README.md](backend/README.md) |
| **4** | **`frontend`** | `c:\MY_LAB\telco project\frontend` | `azure-pipelines.yml` | [frontend/README.md](frontend/README.md) |

- **Complete Step-by-Step Operations Runbook (VM + Docker + Kubernetes):** [MOP-DEPLOYMENT-GUIDE.md](MOP-DEPLOYMENT-GUIDE.md)
- **Root Supporting Files:**
  - `scripts/bootstrap-azure-backend.ps1` — One-time PowerShell setup for Azure Terraform state storage (`rg-tfstate-telco` / `aq01sa2` / `aqlog`).
  - `docker-compose.yml` — Ready-to-run 3-container local Docker sandbox (`postgres` + `backend` + `frontend` on port `8080`).
  - `.gitignore` & `.gitattributes` — Excludes local caches, keeps sub-repos separate, and enforces Linux `LF` line endings.

---

## 5. Choose Your Deployment Track (VMs vs. Docker vs. Kubernetes)

You can deploy **NEXUS 5G** using **any one** of these 3 industry tracks. Do **not** mix tracks inside the same deployment — pick the track that matches your goal.

![NEXUS 5G Deployment Tracks Overview](./docs/diagrams/deployment-tracks.png)

*Editable Mermaid Source: [docs/diagrams/deployment-tracks.mmd](./docs/diagrams/deployment-tracks.mmd)*

| Track | How It Runs | Included in Repo? | Agent Needed? | Best For |
| :--- | :--- | :--- | :--- | :--- |
| **Track 1A: Azure VMs via CI/CD** | 4 Azure DevOps Pipelines (`Telco_Agent` + SSH) | **Yes** (`modules/`, `environment/`, `pipelines/`) | **Yes** (`Telco_Agent`) | Automated enterprise Azure VM provisioning & SSH delivery |
| **Track 1B: VMs via Direct CLI / SSH** | Local Terraform CLI + manual `ssh` into VMs | **Yes** (Terraform + Manual steps in guides) | **No** | Hands-on VM learning or when no CI/CD agent is available |
| **Track 2: Docker Containers** | `docker-compose.yml` locally or images pushed to ACR/ECR | **Local Compose Yes** (`docker-compose.yml`); Prod `Dockerfile` templates in docs | **No** (Optional for CI push) | Instant laptop sandbox or portable container packaging |
| **Track 3: Kubernetes (Azure AKS / AWS EKS)** | Managed K8s Pods (`StatefulSet` DB + `Deployment` API & UI) | Reference architecture, commands & YAML blueprints in docs | **No** (uses `kubectl` or CI) | Auto-scaling, rolling updates, cloud-native AKS / EKS |

---

## 6. Prerequisites Checklist (Read Before Starting Any Track)

| Track | Required Accounts & CLI Tools | Cloud / Network Permissions Needed |
| :--- | :--- | :--- |
| **Track 1A (VM Pipeline)** | Azure Subscription, Azure DevOps Org (`Telco_Agent` Online + Terraform `1.11.1+`), Git, `az` CLI | ARM Service Connection (`prashant-dev-sc`), 3 SSH Service Connections (`telco-*-ssh-sc`), `centralindia` quota (>=6 vCPUs) |
| **Track 1B (Direct VM)** | Workstation with `az` CLI, Terraform `1.11.1+`, Git, SSH client (no ADO agent needed) | Contributor access via `az login`, SSH port `22` access to created VM Public IPs |
| **Track 2 (Docker)** | Docker Desktop / Docker Engine (`24+`) + Docker Compose v2 (`docker compose version`); for cloud push: `az` CLI (Azure ACR) or `aws` CLI (AWS ECR) | Local ports `8080`, `8000`, `5432` free; for registry push: `AcrPush` role (Azure) or `AmazonEC2ContainerRegistryPowerUser` (AWS) |
| **Track 3 (Kubernetes)** | `docker`, `kubectl`, pushed container images; **Azure:** `az` CLI + AKS cluster + ACR; **AWS:** `aws` CLI + `eksctl` + EKS cluster + ECR + EBS CSI add-on | Kubernetes `create/apply` permissions in namespace `nexus5g`, StorageClass for PostgreSQL PVC (`managed-csi` in AKS, `gp3` in EKS), LoadBalancer permissions |

---

## 7. Step-by-Step Guide Overview by Track

### Track 1: Virtual Machine Deployment (Azure Built-In + AWS Mapping)

**First Step -> Last Step (Track 1A Pipeline):**
1. **Step 1 (Storage):** Run `az login` then `.\scripts\bootstrap-azure-backend.ps1` once (`rg-tfstate-telco / aq01sa2 / aqlog`).
2. **Step 2 (Repos):** Push `telco-projec`, `database`, `backend`, `frontend` to 4 empty Azure Repos (uncheck **"Add a README"**).
3. **Step 3 (Infra):** Run `/pipelines/infra-dev.yml` in `telco-projec` -> creates `RG-dev`, `vnet-telco-dev`, 3 subnets, 3 NSGs, and 3 VMs.
4. **Step 4 (SSH Connections):** Create `telco-database-ssh-sc`, `telco-backend-ssh-sc`, `telco-frontend-ssh-sc` with VM Public IPs.
5. **Step 5 (Deploy Apps in Order):** Run **`database`** -> **`backend`** -> **`frontend`** pipelines (do **not** skip this order).
6. **Step 6 (Verify):** Open `http://<FRONTEND_PUBLIC_IP>` -> sign in with **`admin` / `Nexus@2026`**.

*(Prefer **Track 1B Direct CLI/SSH without `Telco_Agent`**? Follow Method B in [environment/README.md](environment/README.md) -> [database/README.md](database/README.md) -> [backend/README.md](backend/README.md) -> [frontend/README.md](frontend/README.md).)*

**Azure vs. AWS Virtual Machine Equivalence (If Building Track 1 on AWS):**

| Component | This Repo on Microsoft Azure | AWS Equivalent Service |
| :--- | :--- | :--- |
| Logical Grouping | Resource Group (`RG-dev`) | Resource Tags / CloudFormation Stack |
| Private Network | Virtual Network (`vnet-telco-dev`, `10.10.0.0/16`) | Amazon VPC (`10.10.0.0/16`) |
| Tier Isolation | 3 Subnets (`10.10.1.0/24`, `10.10.2.0/24`, `10.10.3.0/24`) | Public Subnet (Frontend) + Private Subnets (Backend & DB) |
| Firewall Rules | Network Security Groups (NSGs) | AWS Security Groups (port `8000` from Web SG, `5432` from App SG) |
| Compute VMs | 3 x `Standard_D2als_v6` Ubuntu 22.04 | 3 x Amazon EC2 (`t3.medium` / `c6a.large`) Ubuntu 22.04 |
| Terraform State | Azure Blob Storage (`aq01sa2` / `aqlog`) | Amazon S3 Bucket + DynamoDB State Lock Table |

---

### Track 2: Docker Deployment (Local Compose Included + Cloud ACR / ECR Push)

#### Option 2A: Instant Local Run (`docker-compose.yml` Included in Repo)
1. **Step 1 — Check Prerequisites:** Verify Docker is running:
   ```powershell
   docker version
   docker compose version
   ```
2. **Step 2 — Start All 3 Containers Together:**
   ```powershell
   cd "c:\MY_LAB\telco project"
   docker compose up --build -d
   ```
   *Docker Compose automatically starts PostgreSQL (`01_schema.sql` + `02_seed.sql`), FastAPI backend (`:8000`), and Vite frontend (`:8080 -> :80`).*
3. **Step 3 — Verify & Open Dashboard:**
   ```powershell
   docker compose ps
   ```
   Open `http://localhost:8080` and sign in with **`admin` / `Nexus@2026`**.
4. **Step 4 — Stop & Clean Up (When Done):**
   ```powershell
   docker compose down -v
   ```

#### Option 2B: Production Docker Images (Azure ACR vs. AWS ECR)
First `cd "c:\MY_LAB\telco project"`, create the `Dockerfile` templates shown in [backend/README.md](backend/README.md) and [frontend/README.md](frontend/README.md) (PostgreSQL uses official `postgres:16-alpine` + init SQL `ConfigMap`/volume), then run:

| Step | Microsoft Azure (Azure Container Registry — ACR) | Amazon Web Services (Amazon ECR) |
| :--- | :--- | :--- |
| **1. Create Registry** | `az group create -n RG-aks-dev -l centralindia && az acr create -g RG-aks-dev -n nexustelcoacr --sku Basic` | `aws ecr create-repository --repository-name nexus5g-backend` *(and `nexus5g-frontend`)* |
| **2. Log In** | `az acr login --name nexustelcoacr` | `aws ecr get-login-password --region ap-south-1 \| docker login --username AWS --password-stdin <ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com` |
| **3. Build Images** | `docker build -t nexustelcoacr.azurecr.io/nexus5g-backend:v1 ./backend`<br>`docker build -t nexustelcoacr.azurecr.io/nexus5g-frontend:v1 ./frontend` | `docker build -t <ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-backend:v1 ./backend`<br>`docker build -t <ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-frontend:v1 ./frontend` |
| **4. Push Images** | `docker push nexustelcoacr.azurecr.io/nexus5g-backend:v1`<br>`docker push nexustelcoacr.azurecr.io/nexus5g-frontend:v1` | `docker push <ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-backend:v1`<br>`docker push <ACCOUNT>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-frontend:v1` |

---

### Track 3: Kubernetes Deployment — Azure AKS & AWS EKS (Step-by-Step)

*(Note: This repository's IaC provisions VMs by default. Follow these 7 sequential steps using the container images from Track 2B and the per-tier Kubernetes blueprints inside [database/README.md](database/README.md), [backend/README.md](backend/README.md), and [frontend/README.md](frontend/README.md).)*

1. **Step 1 — Install Prerequisites & Push Images:** Verify `kubectl version --client` and push `nexus5g-backend:v1` + `nexus5g-frontend:v1` to **ACR** (Azure) or **ECR** (AWS).
2. **Step 2 — Create Cluster & Configure `kubectl` Context:**
   - **Azure (AKS):**
     ```bash
     az group create -n RG-aks-dev -l centralindia
     az aks create -g RG-aks-dev -n aks-nexus5g-dev --node-count 2 --node-vm-size Standard_B2s --attach-acr nexustelcoacr --generate-ssh-keys
     az aks get-credentials -g RG-aks-dev -n aks-nexus5g-dev
     ```
   - **AWS (EKS):**
     ```bash
     eksctl create cluster --name eks-nexus5g-dev --region ap-south-1 --nodegroup-name workers --node-type t3.medium --nodes 2
     eksctl utils associate-iam-oidc-provider --cluster eks-nexus5g-dev --region ap-south-1 --approve
     eksctl create iamserviceaccount --name ebs-csi-controller-sa --namespace kube-system --cluster eks-nexus5g-dev --region ap-south-1 --role-name AmazonEKS_EBS_CSI_DriverRole --attach-policy-arn arn:aws:iam::aws:policy/service-role/AmazonEBSCSIDriverPolicy --approve
     eksctl create addon --name aws-ebs-csi-driver --cluster eks-nexus5g-dev --region ap-south-1 --service-account-role-arn arn:aws:iam::<AWS_ACCOUNT_ID>:role/AmazonEKS_EBS_CSI_DriverRole --force
     aws eks update-kubeconfig --region ap-south-1 --name eks-nexus5g-dev
     ```
   Verify connection: `kubectl get nodes` (all nodes must show `Ready`).
3. **Step 3 — Create Namespace & Database/JWT Secrets (Safe to Re-Run):**
   ```bash
   kubectl create namespace nexus5g --dry-run=client -o yaml | kubectl apply -f -
   kubectl create secret generic nexus5g-secrets -n nexus5g \
     --from-literal=POSTGRES_DB=nexus5g \
     --from-literal=POSTGRES_USER=nexus_app \
     --from-literal=POSTGRES_PASSWORD=Nexus5gDb2026 \
     --from-literal=DATABASE_URL=postgresql://nexus_app:Nexus5gDb2026@nexus5g-db.nexus5g.svc.cluster.local:5432/nexus5g \
     --from-literal=JWT_SECRET=nexus5g-k8s-prod-jwt-secret-2026 \
     --dry-run=client -o yaml | kubectl apply -f -
   ```
4. **Step 4 — Deploy Tier 1: PostgreSQL (`nexus5g-db`)** -> [database/README.md](database/README.md) (`ConfigMap` + `StatefulSet` + `PVC` + `ClusterIP :5432`).
5. **Step 5 — Deploy Tier 2: FastAPI Backend (`nexus5g-api`)** -> [backend/README.md](backend/README.md) (`Deployment` + `/health` probe + `ClusterIP :8000`).
6. **Step 6 — Deploy Tier 3: Nginx Frontend (`nexus5g-ui`)** -> [frontend/README.md](frontend/README.md) (`ConfigMap` Nginx `/api/` proxy -> `Deployment` -> `LoadBalancer :80`).
7. **Step 7 — Verify Live URL:**
   ```bash
   kubectl get pods,svc -n nexus5g
   ```
   Wait until `nexus5g-ui` gets an `EXTERNAL-IP` (Azure Load Balancer IP or AWS ELB hostname), open `http://<EXTERNAL-IP>`, and sign in with **`admin` / `Nexus@2026`**.

---

## 8. Azure vs. AWS Cloud Architecture Comparison

| Concern | Azure VM Track (Built-In) | Azure AKS Track | AWS EKS Track |
| :--- | :--- | :--- | :--- |
| **Compute** | 3 x Ubuntu 22.04 VMs (`Standard_D2als_v6`) | AKS Worker Nodes + Pods | EKS Worker Nodes / Managed Node Group |
| **Networking & Isolation** | `vnet-telco-dev` + 3 Subnets + 3 NSGs | Azure VNet / CNI + K8s NetworkPolicies | Amazon VPC + Security Groups + K8s NetworkPolicies |
| **Registry** | N/A (Direct artifact SSH push) | Azure Container Registry (ACR) | Amazon Elastic Container Registry (ECR) |
| **Database Persistence** | Local PostgreSQL 14 on DB VM | StatefulSet PVC (`managed-csi`) or Azure DB for PostgreSQL | StatefulSet PVC (`gp3` EBS CSI) or Amazon RDS PostgreSQL |
| **Public Ingress** | Frontend VM PIP (`pip-telco-frontend-dev`) | Azure Standard LoadBalancer / App Gateway Ingress | AWS NLB / ALB Ingress Controller |

For complete copy-paste manifests and zero-guesswork troubleshooting across all 3 tracks, open [MOP-DEPLOYMENT-GUIDE.md](MOP-DEPLOYMENT-GUIDE.md).
