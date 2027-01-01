# NEXUS 5G | Telco Network Operations Platform

**NEXUS 5G** is an enterprise-grade, 3-tier **Telecom Network Operations Center (NOC)** platform ready to run on **Microsoft Azure Virtual Machines**, **Docker Containers**, and **Kubernetes (Azure AKS & AWS EKS)** — featuring zero-trust network isolation, PBKDF2-SHA256 + HS256 JWT RBAC security, and automated CI/CD quality gates.

---

## 1. Enterprise High-Level Architecture (HLD)

![NEXUS 5G Enterprise High-Level Architecture](./docs/diagrams/nexus5g-hld.png)

*Editable Mermaid Source: [docs/diagrams/nexus5g-hld.mmd](./docs/diagrams/nexus5g-hld.mmd)*

---

## 2. Enterprise Low-Level Design (LLD) & Security Boundary Flow

![NEXUS 5G Enterprise Low-Level Design](./docs/diagrams/nexus5g-lld.png)

*Editable Mermaid Source: [docs/diagrams/nexus5g-lld.mmd](./docs/diagrams/nexus5g-lld.mmd)*

### LLD Key Engineering Capabilities
- **Multi-Cluster Telemetry Model:** Tracks 42 clusters (`2,842` sites platform summary), 12 Indian regional clusters, 65 Cluster A sites, and per-sector RF metrics (`ALPHA`, `BETA`, `GAMMA`: RSRP, SINR, Active Users, DL/UL Mbps, Load %).
- **Digital Twin & Shelter Telemetry:** Tower + shelter visual racks (`BBU-01`, `RRU-A/B/C`, `PRI`, `Router`, `ODF`, `Switch`, `SMPS`, `Battery`), shelter environmental sensors (`HVAC`, `Fire`, `Humidity`, `Door`, `AC`), and power chain (`Grid -> ATS -> PDB -> Rectifier -> Battery -> DC Dist.`).
- **Core & Transmission Monitoring:** `4G EPC` (`MME`, `SGW`, `PGW`, `HSS`, `PCRF`), `5G Core` (`AMF`, `SMF`, `UPF`, `UDM`, `AUSF`, `NRF`), and Microwave / Fiber links.
- **Zero-Trust Network Isolation:** Frontend accepts ports `80/443`, Backend port `8000` accepts traffic only from Frontend subnet/service, and PostgreSQL port `5432` accepts traffic only from Backend.

---

## 3. Repository Map (4 Separate Repositories)

| Repo # | Purpose | GitHub Repo | Included Container & K8s Files | Detailed Guide |
| :- | :--- | :--- | :--- | :--- |
| **1** | **Infrastructure, Docker & AKS Stack** | `nexus5g-telco-infra` | `environment/`, `modules/`, `pipelines/`, `docker/docker-compose.yml`, `kubernetes/` | [environment/README.md](environment/README.md) |
| **2** | **PostgreSQL Database Tier** | `nexus5g-telco-database` | `01_schema.sql`, `02_seed.sql`, `Dockerfile`, `docker-compose.yml`, `k8s/database.yaml` | [database/README.md](database/README.md) |
| **3** | **FastAPI Backend API Tier** | `nexus5g-telco-backend` | `main.py`, `auth.py`, `tests/`, `Dockerfile`, `docker-compose.yml`, `k8s/backend.yaml` | [backend/README.md](backend/README.md) |
| **4** | **React 18 UI + Nginx Tier** | `nexus5g-telco-frontend` | `src/`, `nginx.conf`, `Dockerfile`, `docker-compose.yml`, `k8s/frontend.yaml` | [frontend/README.md](frontend/README.md) |

- **Complete Step-by-Step Operations Runbook:** [MOP-DEPLOYMENT-GUIDE.md](MOP-DEPLOYMENT-GUIDE.md)

---

## 4. Choose Your Deployment Track (VMs vs. Docker vs. Azure AKS)

Pick **ONE** track below — never mix Track 1 (VMs) and Track 3 (Kubernetes) in the same runtime.

![NEXUS 5G Deployment Tracks Overview](./docs/diagrams/deployment-tracks.png)

*Editable Mermaid Source: [docs/diagrams/deployment-tracks.mmd](./docs/diagrams/deployment-tracks.mmd)*

---

## 5. Prerequisites Checklist by Track

| Track | Required Tools & Access |
| :--- | :--- |
| **Track 1: Azure VMs (ADO Pipelines or Direct SSH)** | Azure Subscription (`centralindia` >= 6 vCPU quota), `az` CLI, Terraform `1.11.1+`, Git *(plus `Telco_Agent` + ARM/SSH Service Connections only if using ADO Pipelines)* |
| **Track 2: Docker Containers (Full Stack or Per-Repo)** | Docker Engine / Docker Desktop (`24+`), Docker Compose v2 (`docker compose version`), free local ports `8080`, `8000`, `5432` |
| **Track 3: Kubernetes (Azure AKS / AWS EKS)** | Docker + `kubectl`; **Azure AKS:** `az` CLI + Azure Container Registry (**ACR**) + AKS Cluster; **AWS EKS:** `aws` CLI + `eksctl` + **ECR** + `aws-ebs-csi-driver` |

---

## 6. Track 1 — Azure VMs Step-by-Step (Terraform + ADO CI/CD)

1. Run `.\scripts\bootstrap-azure-backend.ps1` once (`az login`) to create Terraform state storage (`rg-tfstate-telco / aq01sa2 / aqlog`).
2. Run `/pipelines/infra-dev.yml` (or run `terraform apply -var-file="dev.tfvars"` locally inside `environment/dev`) to create `RG-dev` and the 3 isolated VMs (`Frontend .1.10`, `Backend .2.10`, `Database .3.10`).
3. Deploy the 3 app tiers in strict order: **`database`** -> **`backend`** -> **`frontend`** (via ADO pipelines or manual SSH steps in each repo README).
4. Open `http://<FRONTEND_VM_PUBLIC_IP>` and sign in with **`admin` / `Nexus@2026`**.

*(AWS VM Equivalent: Use a `10.10.0.0/16` VPC, 3 subnets, Security Groups for ports `80/443`, `8000`, `5432`, 3 Ubuntu 22.04 EC2 VMs, and S3 + DynamoDB state locking.)*

---

## 7. Track 2 — Docker Step-by-Step (`docker/docker-compose.yml` + Individual Images)

![NEXUS 5G Docker Architecture and Workflow](./docs/diagrams/docker-workflow.png)

*Editable Mermaid Source: [docs/diagrams/docker-workflow.mmd](./docs/diagrams/docker-workflow.mmd)*

Each of the 4 repositories ships its own `Dockerfile` and `docker-compose.yml` — **no broken paths when cloned from GitHub**. Use **Option A** to launch all 3 connected containers in one command, or **Option B** to practice/run every individual Docker step from `build` to `pull`.

### Option A: Run Full 3-Tier Stack Together (`nexus5g-telco-infra`)
```bash
# 1. Clone repo and check Docker installation
git clone https://github.com/Irshad50/nexus5g-telco-infra.git
cd nexus5g-telco-infra
docker version && docker compose version
```
*Why we use this:* Downloads `docker/docker-compose.yml` and confirms Docker Engine and Docker Compose are installed and running.

```bash
# 2. Build & start Database + Backend + Frontend together (direct from GitHub repos)
docker compose -f docker/docker-compose.yml up --build -d
```
*Why we use this:* Automatically builds all 3 images from GitHub, waits until PostgreSQL and FastAPI pass their healthchecks, and connects them on `nexus5g-net`.

```bash
# 2 (Alternative). If you already cloned database/, backend/, and frontend/ next to this folder
docker compose --env-file docker/.env.local.example -f docker/docker-compose.yml up --build -d
```
*Why we use this:* Uses your local sibling folders instead of pulling from GitHub during build.

```bash
# 3. Verify running containers, logs, and API health
docker compose -f docker/docker-compose.yml ps
docker compose -f docker/docker-compose.yml logs --tail=50
curl -s http://localhost:8080/health
# Expected: {"status":"ok","service":"nexus5g-api","database":"postgresql"}
```
*Why we use this:* Confirms all 3 services are `healthy`, checks recent startup logs, and proves Nginx is reaching FastAPI and PostgreSQL. Then open **`http://localhost:8080`** and sign in with **`admin` / `Nexus@2026`**.

```bash
# 4. Stop and remove containers + database volume
docker compose -f docker/docker-compose.yml down -v
```
*Why we use this:* Cleanly stops and removes all 3 containers, the bridge network, and the `nexus5g_pgdata` volume for a completely clean reset.

### Option B: Standard 10-Step Docker Workflow (Build, Run, Debug, Push, Pull)
Every app repo ([Database](https://github.com/Irshad50/nexus5g-telco-database), [Backend](https://github.com/Irshad50/nexus5g-telco-backend), [Frontend](https://github.com/Irshad50/nexus5g-telco-frontend)) follows this exact 10-step Docker lifecycle *(shown below using the Backend image as an example; repeat the same pattern in `database/` and `frontend/`)*:

```bash
# 1. Build image (run inside the cloned app folder)
docker build -t nexus5g-backend:v1 .
```
*Why we use this:* Reads the folder's `Dockerfile` and creates a reusable local Docker image tagged `v1`.

```bash
# 2. List images
docker images
```
*Why we use this:* Shows all built images on your machine so you can confirm name, tag, and size.

```bash
# 3. Run container
docker run -d --name nexus5g-api -p 8000:8000 nexus5g-backend:v1
```
*Why we use this:* Starts a live container in the background (`-d`), assigns it a readable name (`--name`), and maps container port `8000` to host port `8000`.

```bash
# 4. Check containers
docker ps
docker ps -a
```
*Why we use this:* `docker ps` lists only running containers; `docker ps -a` lists all containers including stopped or crashed ones.

```bash
# 5. Enter container
docker exec -it nexus5g-api bash
```
*Why we use this:* Opens an interactive shell inside the running container to inspect files or test commands (`bash` for Backend, `sh` for Alpine Database/Frontend; type `exit` to leave).

```bash
# 6. Check logs
docker logs nexus5g-api
```
*Why we use this:* Displays console output from the app inside the container so you can verify startup or inspect errors.

```bash
# 7. Stop and remove
docker stop nexus5g-api
docker rm nexus5g-api
```
*Why we use this:* Stops the running container (`stop`) and deletes the container instance (`rm`) before re-running.

```bash
# 8. Tag image
docker tag nexus5g-backend:v1 YOUR_USERNAME/nexus5g-backend:v1
```
*Why we use this:* Attaches your Docker Hub username (or `nexustelcoacr.azurecr.io/` for Azure ACR) so Docker knows which registry to push to.

```bash
# 9. Login and push
docker login
docker push YOUR_USERNAME/nexus5g-backend:v1
```
*Why we use this:* Authenticates your registry account and uploads the tested image to the remote registry.

```bash
# 10. Pull on another server
docker pull YOUR_USERNAME/nexus5g-backend:v1
```
*Why we use this:* Downloads the exact pre-built image onto another server, VM, or Kubernetes node without rebuilding.

- **Per-Repo Step-by-Step Guides:** See [database/README.md](https://github.com/Irshad50/nexus5g-telco-database#track-2-run-database-using-docker-step-by-step-guide), [backend/README.md](https://github.com/Irshad50/nexus5g-telco-backend#track-2-run-backend-api-using-docker-step-by-step-guide), and [frontend/README.md](https://github.com/Irshad50/nexus5g-telco-frontend#track-2-run-frontend-ui-using-docker-step-by-step-guide) for each service's exact port, shell (`sh` vs `bash`), and environment flags.

---

## 8. Track 3 — Kubernetes Deployment Step-by-Step (Azure AKS Recommended)

![NEXUS 5G Azure AKS Deployment Flow](./docs/diagrams/kubernetes-aks-flow.png)

*Editable Mermaid Source: [docs/diagrams/kubernetes-aks-flow.mmd](./docs/diagrams/kubernetes-aks-flow.mmd)*

All AKS manifests live ready to apply inside **`kubernetes/`** (`00-namespace-secrets.yaml`, `01-database.yaml`, `02-backend.yaml`, `03-frontend.yaml`, `kustomization.yaml`).

### Azure AKS Deployment (Step 1 to Step 6)

#### Step 1: Create Resource Group, ACR & AKS Cluster
```bash
az login
az group create --name RG-aks-dev --location centralindia
az acr create --resource-group RG-aks-dev --name nexustelcoacr --sku Basic
az aks create \
  --resource-group RG-aks-dev \
  --name aks-nexus5g-dev \
  --node-count 2 \
  --node-vm-size Standard_B2s \
  --attach-acr nexustelcoacr \
  --generate-ssh-keys
az aks get-credentials --resource-group RG-aks-dev --name aks-nexus5g-dev
kubectl get nodes
```

#### Step 2: Build & Push All 3 Container Images to ACR
*(Use `az acr build` so ACR builds directly in Azure or use `docker build` + `docker push`.)*
```bash
az acr login --name nexustelcoacr
docker build -t nexustelcoacr.azurecr.io/nexus5g-database:v1 https://github.com/Irshad50/nexus5g-telco-database.git#main
docker build -t nexustelcoacr.azurecr.io/nexus5g-backend:v1  https://github.com/Irshad50/nexus5g-telco-backend.git#main
docker build -t nexustelcoacr.azurecr.io/nexus5g-frontend:v1 https://github.com/Irshad50/nexus5g-telco-frontend.git#main

docker push nexustelcoacr.azurecr.io/nexus5g-database:v1
docker push nexustelcoacr.azurecr.io/nexus5g-backend:v1
docker push nexustelcoacr.azurecr.io/nexus5g-frontend:v1
```
*(If you chose a custom ACR name other than `nexustelcoacr`, update the image prefix in `kubernetes/01-database.yaml`, `02-backend.yaml`, and `03-frontend.yaml`.)*

#### Step 3: Apply Namespace & Secrets
```bash
kubectl apply -f kubernetes/00-namespace-secrets.yaml
```

#### Step 4: Deploy Database -> Wait Until Ready -> Deploy Backend -> Deploy Frontend
```bash
kubectl apply -f kubernetes/01-database.yaml
kubectl rollout status statefulset/nexus5g-db -n nexus5g

kubectl apply -f kubernetes/02-backend.yaml
kubectl rollout status deployment/nexus5g-api -n nexus5g

kubectl apply -f kubernetes/03-frontend.yaml
kubectl rollout status deployment/nexus5g-ui -n nexus5g
```
*(Or apply all manifests together once familiar: `kubectl apply -k kubernetes/`)*

#### Step 5: Verify Pods & Retrieve Public LoadBalancer IP
```bash
kubectl get pods,svc -n nexus5g
kubectl get svc nexus5g-ui -n nexus5g -w
```

#### Step 6: Open Live NEXUS 5G Dashboard
1. Wait until `EXTERNAL-IP` appears for `nexus5g-ui`.
2. Check `http://<EXTERNAL-IP>/health` -> `{"status":"ok","service":"nexus5g-api","database":"postgresql"}`.
3. Open `http://<EXTERNAL-IP>` and sign in with **`admin` / `Nexus@2026`**.

### Deploying Track 3 on AWS EKS Instead of Azure AKS
1. Create ECR repositories (`nexus5g-database`, `nexus5g-backend`, `nexus5g-frontend`), build/push all 3 images to ECR (`aws ecr get-login-password ... | docker login ...`).
2. Create cluster with EBS CSI IAM role (`eksctl create cluster`, `eksctl create iamserviceaccount ... AmazonEBSCSIDriverPolicy`, `eksctl create addon --name aws-ebs-csi-driver ...`, `aws eks update-kubeconfig`).
3. Replace `nexustelcoacr.azurecr.io` in `kubernetes/01-03*.yaml` with `<AWS_ACCOUNT_ID>.dkr.ecr.<REGION>.amazonaws.com` and run Step 3 to Step 6 identically.

For full troubleshooting, rollback (`terraform destroy` / `kubectl delete ns nexus5g`), and production hardening, open [MOP-DEPLOYMENT-GUIDE.md](MOP-DEPLOYMENT-GUIDE.md).
