# NEXUS 5G Platform — Enterprise Method of Procedure (MOP)

| Document Metadata | Details |
| :--- | :--- |
| **MOP ID / Version** | `MOP-NEXUS5G-v2.0` |
| **Platform Stack** | React 18 + TypeScript + Nginx (Frontend) \| Python FastAPI + JWT/RBAC (Backend) \| PostgreSQL 14/16 (Database) |
| **Supported Tracks** | **Track 1:** Azure VMs (CI/CD or Direct SSH) \| **Track 2:** Docker Containers \| **Track 3:** Kubernetes (Azure AKS / AWS EKS) |
| **Target Audience** | DevOps Engineers, Cloud Architects, and First-Time Deployers (Zero Prior Setup Assumed) |
| **Estimated Time** | `10–15 min` (Track 1A / 2A) \| `20–30 min` (Track 1B / Track 3 Cluster Provisioning + Deploy) |
| **Built-In vs. Reference** | **Track 1 (Azure VMs)** & **Track 2A (`docker-compose.yml`)** are built into the repo; **Track 2B/3** include complete copy-ready templates |

![NEXUS 5G Deployment Tracks Overview](./docs/diagrams/deployment-tracks.png)

---

## Security, IP Addressing & Credential Reference Notice

> **Important for Enterprise & Public Repositories:**
> - **Zero Real Public IPs Exposed:** No live external/public IPs are stored anywhere in this guide. Always retrieve your live endpoint dynamically (`az vm list`, `kubectl get svc`) where shown as `<PUBLIC_IP>`.
> - **Example / Reference Private IPs:** Private RFC1918 addresses (`10.10.1.10`, `10.10.2.10`, `10.10.3.10` inside `10.10.0.0/16`) and Azure DevOps example URLs shown below belong to the **reference Dev lab topology**. Substitute your own VNet/VPC CIDR, organization URL, and unique storage/registry names for customer environments.
> - **Production Secret Handling:** Demo passwords (`Nexus@2026`, `Nexus5gDb2026`, `Telco@9113#Dev`) and example JWT keys are strictly for initial sandbox bootstrap. For production enterprises, rotate all credentials immediately and inject secrets via **Azure Key Vault / ADO Variable Groups / Kubernetes Secrets + TLS (HTTPS `:443`)**.

---

## Choose ONE Deployment Track

| If You Want To... | Choose This Track | Agent Needed? | Start At |
| :--- | :--- | :--- | :--- |
| Deploy on **3 Azure VMs automatically** using Azure DevOps YAML pipelines | **Track 1A** | Yes (`Telco_Agent`) | Step 0 -> Track 1A |
| Deploy on **Azure (or AWS) VMs manually** using local Terraform + SSH | **Track 1B** | **No** | Step 0 -> Track 1B |
| Run all 3 tiers **locally in Docker** in 2 minutes (or push images to **ACR / ECR**) | **Track 2** | **No** | Step 0 -> Track 2 |
| Deploy containers on managed **Kubernetes (Azure AKS or AWS EKS)** | **Track 3** | **No** | Step 0 -> Track 2B -> Track 3 |

*(Never run Track 1A and Track 1B together — Track 1A pipelines already automate every step of Track 1B.)*

---

## Step 0: First-Time Workstation Prerequisites (Check & Install Once)

Run these checks in your terminal (**Windows PowerShell** or **Git Bash / Linux**). Only install tools required for your chosen track:

### Required Tool Versions & Quick Install (Windows PowerShell)

| Tool | Required For | Verify Command | Quick Install (`winget` on Windows) |
| :--- | :--- | :--- | :--- |
| **Git** | All Tracks | `git --version` | `winget install Git.Git` |
| **Azure CLI (`az`)** | Track 1, 2B (ACR), 3 (AKS) | `az version` | `winget install Microsoft.AzureCLI` |
| **Terraform (`1.11.1+`)** | Track 1 (VMs) | `terraform version` | `winget install Hashicorp.Terraform` |
| **Docker + Compose v2** | Track 2, 3 | `docker version` & `docker compose version` | `winget install Docker.DockerDesktop` |
| **`kubectl`** | Track 3 (AKS / EKS) | `kubectl version --client` | `winget install Kubernetes.kubectl` |
| **AWS CLI + `eksctl`** | AWS ECR / EKS Only | `aws --version` & `eksctl version` | `winget install Amazon.AWSCLI` & `eksctl` |

*(Linux/Ubuntu users: use official package managers `apt` / `curl` for `az`, `terraform`, `docker.io`, `kubectl`, `awscli`, `eksctl`.)*

### Azure DevOps Git Authentication Note (For Freshers)
When pushing to Azure Repos (`git push`), if Git asks for a username/password and Microsoft browser sign-in does not appear:
1. Open Azure DevOps -> **Repos -> Files -> Clone -> Generate Git Credentials**.
2. Copy the temporary username/password and paste it when prompted in terminal.

---

# TRACK 1: Virtual Machine Deployment (Azure Built-In IaC & Pipelines)

## 1. Repository Map (4 Separate Azure Repos)

Create **4 empty repositories** in your Azure DevOps Project (**Repos -> Files -> New repository**):

| Repo # | Reference Repo Name | Local Folder to Push | Exact Files That Belong in This Repo | Pipeline YAML |
| :--- | :--- | :--- | :--- | :--- |
| **Repo 1** | **`telco-projec`** | `c:\MY_LAB\telco project` | `environment/`, `modules/`, `pipelines/`, `scripts/`, `docs/`, `.gitignore`, `.gitattributes`, `docker-compose.yml`, `README.md`, `MOP-DEPLOYMENT-GUIDE.md` | `/pipelines/infra-dev.yml` (`/infra-qa.yml`, `/infra-prod.yml`) |
| **Repo 2** | **`database`** | `c:\MY_LAB\telco project\database` | `01_schema.sql`, `02_seed.sql`, `azure-pipelines.yml`, `docs/`, `.gitattributes`, `README.md` | `/azure-pipelines.yml` |
| **Repo 3** | **`backend`** | `c:\MY_LAB\telco project\backend` | `main.py`, `auth.py`, `config.py`, `database.py`, `seed_data.py`, `requirements.txt`, `tests/`, `azure-pipelines.yml`, `docs/`, `.gitignore`, `.gitattributes`, `README.md` | `/azure-pipelines.yml` |
| **Repo 4** | **`frontend`** | `c:\MY_LAB\telco project\frontend` | `package.json`, `package-lock.json`, `tsconfig.json`, `vite.config.ts`, `index.html`, `src/`, `azure-pipelines.yml`, `docs/`, `.gitignore`, `.gitattributes`, `README.md` | `/azure-pipelines.yml` |

### Purpose of Supporting Files in Repo 1
- **`scripts/bootstrap-azure-backend.ps1`:** Run **once** on your workstation to create the Azure Storage account (`rg-tfstate-telco` / `aq01sa2` / `aqlog`) where Terraform stores its state file. Never run inside VMs.
- **`.gitignore`:** Keeps temporary build/state artifacts (`.terraform/`, `node_modules/`, `.venv/`, `*.db`) out of Git, and isolates `database/`, `backend/`, and `frontend/` from Repo 1.
- **`.gitattributes`:** Keeps `.sh`, `.sql`, `.tf`, `.yml` in Linux `LF` format so Ubuntu VMs never fail with Windows `\r` line-ending errors.
- **`docker-compose.yml`:** Used **only** for Track 2 local Docker sandbox (`docker compose up --build`). Ignored by VM pipelines.

---

## Pre-Flight Check Before Running Track 1A Pipelines (For Freshers)

Complete these 4 checks in **Azure DevOps** before triggering pipelines (or skip ADO completely and use **Track 1B** below):
1. **Install Terraform Extension:** Organization Settings -> Extensions -> Browse marketplace -> install **Terraform** (by Microsoft DevLabs).
2. **Create ARM Service Connection (`prashant-dev-sc`):** Project Settings -> Service connections -> New -> **Azure Resource Manager** -> grant permission to all pipelines -> name it to match `backendServiceArm` in `/pipelines/infra-dev.yml`.
3. **Self-Hosted Agent Pool Online:** Project Settings -> Agent pools -> ensure your self-hosted agent host has **Terraform `1.11.1+`** installed and shows **Online**.
4. **Important YAML Alignment Check:** Confirm `pool:` and `sshEndpoint:` inside `/pipelines/*.yml` and `*/azure-pipelines.yml` match the **exact Agent Pool name and SSH Service Connection names** created in your ADO Project Settings before clicking **Run**.
5. **Quota Note:** Each environment deploys 3 `Standard_D2als_v6` VMs (**6 vCPUs** total). Verify `az vm list-usage -l centralindia -o table` has at least `6` available vCPUs.

---

## Track 1A Steps: Automated Azure DevOps Pipelines (10–15 Minutes)

### Step 1: Create Remote Terraform State Storage (One Time Only)
```powershell
az login
az account show
cd "c:\MY_LAB\telco project"
.\scripts\bootstrap-azure-backend.ps1
```
- **Expected Result:** Prints `Azure Terraform backend ready: rg-tfstate-telco / aq01sa2 / aqlog`. *(Note: Storage account names in Azure are globally unique — change `aq01sa2` inside the script and `provider.tf` if already taken by another tenant.)*

### Step 2: Create 4 Empty Azure Repos & Push Code
When creating **`telco-projec`**, **`database`**, **`backend`**, and **`frontend`** in Azure DevOps:
1. **UNCHECK "Add a README"** and keep **".gitignore: None"** -> click **Create**.
2. Replace `<YOUR_ADO_ORG_URL>` below with your own Azure DevOps Git URL (`https://<org>@dev.azure.com/<org>/<project>/_git`):

- **2A — Push Repo 1 (`telco-projec`):**
  ```powershell
  cd "c:\MY_LAB\telco project"
  git init
  git add .
  git commit -m "Add NEXUS 5G 3-VM Terraform infrastructure"
  git branch -M main
  git remote add origin <YOUR_ADO_ORG_URL>/telco-projec
  git push -u origin main
  ```
- **2B — Push Repo 2 (`database`):**
  ```powershell
  cd "c:\MY_LAB\telco project\database"
  git init
  git add .
  git commit -m "Add NEXUS 5G database SQL and pipeline"
  git branch -M main
  git remote add origin <YOUR_ADO_ORG_URL>/database
  git push -u origin main
  ```
- **2C — Push Repo 3 (`backend`):**
  ```powershell
  cd "c:\MY_LAB\telco project\backend"
  git init
  git add .
  git commit -m "Add NEXUS 5G FastAPI backend and pipeline"
  git branch -M main
  git remote add origin <YOUR_ADO_ORG_URL>/backend
  git push -u origin main
  ```
- **2D — Push Repo 4 (`frontend`):**
  ```powershell
  cd "c:\MY_LAB\telco project\frontend"
  git init
  git add .
  git commit -m "Add NEXUS 5G React UI dashboard and pipeline"
  git branch -M main
  git remote add origin <YOUR_ADO_ORG_URL>/frontend
  git push -u origin main
  ```

### Step 3: Run Pipeline 1 — Provision the 3 Azure VMs
1. In Azure DevOps -> **Pipelines -> New pipeline -> Azure Repos Git -> `telco-projec`**.
2. Select **Existing Azure Pipelines YAML file** -> **`/pipelines/infra-dev.yml`** (`infra-qa.yml` for QA, `infra-prod.yml` for Prod) -> **Continue -> Run**.
3. **Verify:** Wait until **Validate -> Plan -> Apply** all show green checkmarks (`20` resources added). Confirm VMs & dynamic IPs exist:
   ```powershell
   az vm list -d -g RG-dev --query "[].{VM:name, PrivateIP:privateIps, PublicIP:publicIps, State:powerState}" -o table
   ```

### Step 4: Create the 3 SSH Service Connections in Azure DevOps
Using the `PublicIP` values from Step 3, go to **Project Settings -> Service connections -> New service connection -> SSH**, enter Port **`22`**, Username **`azureadmin`**, Password **`Telco@9113#Dev`** *(Reference Dev password; QA: `Telco@9113#Qa1`, Prod: `Telco@9113#Prod`)*, check **Grant access permission to all pipelines**, and create:
1. Database SSH connection -> Host: `<DATABASE_VM_PUBLIC_IP>` *(e.g. `telco-database-ssh-sc`)*
2. Backend SSH connection -> Host: `<BACKEND_VM_PUBLIC_IP>` *(e.g. `telco-backend-ssh-sc`)*
3. Frontend SSH connection -> Host: `<FRONTEND_VM_PUBLIC_IP>` *(e.g. `telco-frontend-ssh-sc`)*

### Step 5: Run Pipeline 2 — Database Tier (`database` Repo)
1. **Pipelines -> New pipeline -> `database` -> `/azure-pipelines.yml` -> Run**.
2. **Verify:** Both stages pass green and log ends with `PostgreSQL ready and seeded.` *(Installed PostgreSQL 14 on DB VM reference IP `10.10.3.10`, restricted to private VNet `10.0.0.0/8`.)*

### Step 6: Run Pipeline 3 — Backend API Tier (`backend` Repo)
1. **Pipelines -> New pipeline -> `backend` -> `/azure-pipelines.yml` -> Run**. *(For QA/Prod, override `DB_PRIVATE_IP` to `10.20.3.10` or `10.30.3.10`.)*
2. **Verify:** Stages pass `pytest tests -v`, start `nexus5g-api.service` on Backend VM reference IP `10.10.2.10:8000`, and `/health` returns `{"status":"ok","service":"nexus5g-api","database":"postgresql"}`.

### Step 7: Run Pipeline 4 — Frontend Dashboard Tier (`frontend` Repo)
1. **Pipelines -> New pipeline -> `frontend` -> `/azure-pipelines.yml` -> Run**. *(For QA/Prod, override `BACKEND_PRIVATE_IP` to `10.20.2.10` or `10.30.2.10`.)*
2. **Verify:** `Telco_Agent` builds `./dist` using Node 20, copies assets to `/var/www/html` on Frontend VM (`10.10.1.10`), and configures Nginx `/api/` proxy.

### Step 8: Verify Live Application in Browser
Open `http://<FRONTEND_VM_PUBLIC_IP>` -> verify `http://<FRONTEND_VM_PUBLIC_IP>/health` returns JSON `status: ok`, then sign in with demo account **`admin` / `Nexus@2026`** (other demo RBAC roles: `noc / Noc@2026`, `operator / Operator@2026`, `viewer / Viewer@2026`).

---

## Track 1B: Direct Local CLI + VM SSH (Zero ADO Agent Needed)

Use this path if you do **not** have an Azure DevOps agent pool:
1. **Step 1 (Azure Infra Locally):**
   ```powershell
   az login
   cd "c:\MY_LAB\telco project"
   .\scripts\bootstrap-azure-backend.ps1
   cd "c:\MY_LAB\telco project\environment\dev"
   terraform init && terraform validate && terraform apply -var-file="dev.tfvars"
   az vm list -d -g RG-dev --query "[].{VM:name, PrivateIP:privateIps, PublicIP:publicIps}" -o table
   ```
2. **Step 2 (Database VM via Direct SSH):** Follow **Track 1B** inside [database/README.md](database/README.md) (`ssh azureadmin@<DATABASE_VM_PUBLIC_IP>`).
3. **Step 3 (Backend VM via Direct SSH):** Follow **Track 1B** inside [backend/README.md](backend/README.md) (`ssh azureadmin@<BACKEND_VM_PUBLIC_IP>`).
4. **Step 4 (Frontend VM via Direct SSH):** Follow **Track 1B** inside [frontend/README.md](frontend/README.md) (`ssh azureadmin@<FRONTEND_VM_PUBLIC_IP>`).

*(AWS VM Equivalent: To deploy Track 1B on **AWS EC2**, create a `10.10.0.0/16` VPC, 1 Public Subnet + 2 Private Subnets, Security Groups matching ports `80/443`, `8000` (from Frontend SG), `5432` (from Backend SG), and 3 Ubuntu 22.04 EC2 instances — then run Steps 2–4 over SSH.)*

---

# TRACK 2: Docker Containers (Local Compose + Azure ACR / AWS ECR)

## Step 1: Verify Docker Desktop / Engine
```powershell
docker version
docker compose version
```

## Step 2A: Instant Local Sandbox (`docker-compose.yml` Included in Repo)
```powershell
cd "c:\MY_LAB\telco project"
docker compose up --build -d
docker compose ps
```
- **Verify Containers:** Wait ~30 seconds on first run, check `docker compose logs -f backend`, test `http://localhost:8080/health`, and open **`http://localhost:8080`** (`admin` / `Nexus@2026`).
- **Stop & Reset:** `docker compose down -v`.

## Step 2B: Build & Push Production Images for Azure ACR or AWS ECR

1. **Create Reference `Dockerfile` Files** (copy these two blueprints into `backend/Dockerfile` and `frontend/Dockerfile` + `frontend/nginx.conf`):
   - `backend/Dockerfile`:
     ```dockerfile
     FROM python:3.12-slim
     WORKDIR /app
     RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
     COPY requirements.txt .
     RUN pip install --no-cache-dir -r requirements.txt
     COPY . .
     RUN pytest tests -v && rm -f test_nexus5g.db
     EXPOSE 8000
     CMD ["uvicorn", "main:app", "--host", "0.0.0.0", "--port", "8000"]
     ```
   - `frontend/nginx.conf`:
     ```nginx
     server {
         listen 80;
         root /usr/share/nginx/html;
         index index.html;
         location /api/ { proxy_pass http://nexus5g-api:8000/api/; }
         location /health { proxy_pass http://nexus5g-api:8000/health; }
         location / { try_files $uri $uri/ /index.html; }
     }
     ```
   - `frontend/Dockerfile`:
     ```dockerfile
     FROM node:20-alpine AS build
     WORKDIR /app
     COPY package*.json ./
     RUN npm ci
     COPY . .
     RUN npm run build
     FROM nginx:1.27-alpine
     COPY --from=build /app/dist /usr/share/nginx/html
     COPY nginx.conf /etc/nginx/conf.d/default.conf
     EXPOSE 80
     ```

2. **Push to Cloud Registry (Pick Azure ACR OR AWS ECR):**
   *(In Git Bash / Linux terminal, from `cd "c:\MY_LAB\telco project"`. Replace `<ACR_NAME>` with a globally unique lowercase name or `<AWS_ACCOUNT_ID>` with your 12-digit AWS account ID.)*
   - **Microsoft Azure (ACR):**
     ```bash
     az group create -n RG-aks-dev -l centralindia
     az acr create -g RG-aks-dev -n nexustelcoacr --sku Basic
     az acr login --name nexustelcoacr
     docker build -t nexustelcoacr.azurecr.io/nexus5g-backend:v1 ./backend
     docker build -t nexustelcoacr.azurecr.io/nexus5g-frontend:v1 ./frontend
     docker push nexustelcoacr.azurecr.io/nexus5g-backend:v1
     docker push nexustelcoacr.azurecr.io/nexus5g-frontend:v1
     ```
   - **Amazon Web Services (ECR):**
     ```bash
     aws ecr create-repository --repository-name nexus5g-backend --region ap-south-1
     aws ecr create-repository --repository-name nexus5g-frontend --region ap-south-1
     aws ecr get-login-password --region ap-south-1 | docker login --username AWS --password-stdin <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com
     docker build -t <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-backend:v1 ./backend
     docker build -t <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-frontend:v1 ./frontend
     docker push <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-backend:v1
     docker push <AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-frontend:v1
     ```

---

# TRACK 3: Kubernetes Deployment — Azure AKS & AWS EKS (Self-Contained SOP)

## Step 1: Provision Cluster & Connect `kubectl`

- **Option A — Microsoft Azure (AKS attached to ACR):**
  ```bash
  az group create -n RG-aks-dev -l centralindia
  az aks create -g RG-aks-dev -n aks-nexus5g-dev --node-count 2 --node-vm-size Standard_B2s --attach-acr nexustelcoacr --generate-ssh-keys
  az aks get-credentials -g RG-aks-dev -n aks-nexus5g-dev
  kubectl get nodes
  ```
- **Option B — Amazon Web Services (EKS with EBS CSI IAM Driver for PostgreSQL PVC):**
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
  aws eks update-kubeconfig --region ap-south-1 --name eks-nexus5g-dev
  kubectl get nodes
  ```
  - **Expected Result:** Both worker nodes report `STATUS = Ready`.

## Step 2: Create Namespace, Secrets & SQL Init ConfigMap
Run from `cd "c:\MY_LAB\telco project"` in Git Bash / Linux terminal:
```bash
kubectl create namespace nexus5g --dry-run=client -o yaml | kubectl apply -f -

kubectl create secret generic nexus5g-secrets -n nexus5g \
  --from-literal=POSTGRES_DB=nexus5g \
  --from-literal=POSTGRES_USER=nexus_app \
  --from-literal=POSTGRES_PASSWORD=Nexus5gDb2026 \
  --from-literal=DATABASE_URL=postgresql://nexus_app:Nexus5gDb2026@nexus5g-db.nexus5g.svc.cluster.local:5432/nexus5g \
  --from-literal=JWT_SECRET=replace-with-random-32-char-jwt-secret \
  --dry-run=client -o yaml | kubectl apply -f -

kubectl create configmap nexus5g-db-init -n nexus5g \
  --from-file=database/01_schema.sql \
  --from-file=database/02_seed.sql \
  --dry-run=client -o yaml | kubectl apply -f -
```

## Step 3: Deploy Tier 1 — PostgreSQL Database (`k8s-database.yaml`)
```bash
cat <<'EOF' | kubectl apply -f -
apiVersion: apps/v1
kind: StatefulSet
metadata:
  name: nexus5g-db
  namespace: nexus5g
spec:
  serviceName: nexus5g-db
  replicas: 1
  selector:
    matchLabels:
      app: nexus5g-db
  template:
    metadata:
      labels:
        app: nexus5g-db
    spec:
      containers:
        - name: postgres
          image: postgres:16-alpine
          ports:
            - containerPort: 5432
          envFrom:
            - secretRef:
                name: nexus5g-secrets
          env:
            - name: PGDATA
              value: /var/lib/postgresql/data/pgdata
          volumeMounts:
            - name: pgdata
              mountPath: /var/lib/postgresql/data
            - name: init-sql
              mountPath: /docker-entrypoint-initdb.d
          readinessProbe:
            exec:
              command: ["pg_isready", "-U", "nexus_app", "-d", "nexus5g"]
            initialDelaySeconds: 10
            periodSeconds: 5
      volumes:
        - name: init-sql
          configMap:
            name: nexus5g-db-init
  volumeClaimTemplates:
    - metadata:
        name: pgdata
      spec:
        accessModes: ["ReadWriteOnce"]
        resources:
          requests:
            storage: 10Gi
---
apiVersion: v1
kind: Service
metadata:
  name: nexus5g-db
  namespace: nexus5g
spec:
  selector:
    app: nexus5g-db
  ports:
    - port: 5432
      targetPort: 5432
EOF
kubectl rollout status statefulset/nexus5g-db -n nexus5g
kubectl exec -n nexus5g statefulset/nexus5g-db -- psql -U nexus_app -d nexus5g -c "\dt"
```
- **Expected Result:** `12` relational tables listed (`users`, `clusters`, `sites`, `sectors`, etc.).

## Step 4: Deploy Tier 2 — FastAPI Backend (`k8s-backend.yaml`)
Export your registry prefix first (`BACKEND_IMAGE=nexustelcoacr.azurecr.io/nexus5g-backend:v1` on Azure, or `<AWS_ACCOUNT_ID>.dkr.ecr.ap-south-1.amazonaws.com/nexus5g-backend:v1` on AWS):
```bash
export BACKEND_IMAGE="nexustelcoacr.azurecr.io/nexus5g-backend:v1"
cat <<EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nexus5g-api
  namespace: nexus5g
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nexus5g-api
  template:
    metadata:
      labels:
        app: nexus5g-api
    spec:
      containers:
        - name: api
          image: ${BACKEND_IMAGE}
          ports:
            - containerPort: 8000
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: nexus5g-secrets
                  key: DATABASE_URL
            - name: JWT_SECRET
              valueFrom:
                secretKeyRef:
                  name: nexus5g-secrets
                  key: JWT_SECRET
            - name: CORS_ORIGINS
              value: "*"
          readinessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 5
            periodSeconds: 5
          livenessProbe:
            httpGet:
              path: /health
              port: 8000
            initialDelaySeconds: 15
            periodSeconds: 10
---
apiVersion: v1
kind: Service
metadata:
  name: nexus5g-api
  namespace: nexus5g
spec:
  selector:
    app: nexus5g-api
  ports:
    - port: 8000
      targetPort: 8000
EOF
kubectl rollout status deployment/nexus5g-api -n nexus5g
kubectl run curl-check --rm -it --restart=Never -n nexus5g --image=curlimages/curl -- http://nexus5g-api:8000/health
```
- **Expected Result:** `{"status":"ok","service":"nexus5g-api","database":"postgresql"}`.

## Step 5: Deploy Tier 3 — Frontend UI & External LoadBalancer (`k8s-frontend.yaml`)
Export your frontend image (`FRONTEND_IMAGE=nexustelcoacr.azurecr.io/nexus5g-frontend:v1` or ECR equivalent):
```bash
export FRONTEND_IMAGE="nexustelcoacr.azurecr.io/nexus5g-frontend:v1"
cat <<EOF | kubectl apply -f -
apiVersion: v1
kind: ConfigMap
metadata:
  name: nexus5g-nginx-conf
  namespace: nexus5g
data:
  default.conf: |
    server {
        listen 80;
        root /usr/share/nginx/html;
        index index.html;

        location /api/ {
            proxy_pass http://nexus5g-api.nexus5g.svc.cluster.local:8000/api/;
            proxy_http_version 1.1;
            proxy_set_header Host \$host;
            proxy_set_header X-Real-IP \$remote_addr;
            proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
            proxy_read_timeout 120s;
        }
        location /health {
            proxy_pass http://nexus5g-api.nexus5g.svc.cluster.local:8000/health;
        }
        location / {
            try_files \$uri \$uri/ /index.html;
        }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nexus5g-ui
  namespace: nexus5g
spec:
  replicas: 2
  selector:
    matchLabels:
      app: nexus5g-ui
  template:
    metadata:
      labels:
        app: nexus5g-ui
    spec:
      containers:
        - name: web
          image: ${FRONTEND_IMAGE}
          ports:
            - containerPort: 80
          volumeMounts:
            - name: nginx-conf
              mountPath: /etc/nginx/conf.d/default.conf
              subPath: default.conf
      volumes:
        - name: nginx-conf
          configMap:
            name: nexus5g-nginx-conf
---
apiVersion: v1
kind: Service
metadata:
  name: nexus5g-ui
  namespace: nexus5g
spec:
  type: LoadBalancer
  selector:
    app: nexus5g-ui
  ports:
    - port: 80
      targetPort: 80
EOF
kubectl get svc nexus5g-ui -n nexus5g -w
```
Wait for `EXTERNAL-IP` (Azure LoadBalancer IP or AWS ELB hostname), verify `http://<EXTERNAL-IP>/health`, open `http://<EXTERNAL-IP>`, and sign in (`admin` / `Nexus@2026`).

---

## Post-Deployment Enterprise Verification Checklist (Go / No-Go Sign-Off)

| Check # | Verification Target | Command / Browser Action | Expected Pass Result |
| :--- | :--- | :--- | :--- |
| **1** | Database Schema & Seed | `psql` -> `\dt` (VM/Docker/K8s) | `12` tables + `4` seeded RBAC users |
| **2** | Backend API Health | `curl -s http://<HOST>/health` | `{"status":"ok","service":"nexus5g-api","database":"postgresql"}` |
| **3** | Login & JWT Auth | Sign in at UI (`admin` / `Nexus@2026`) | Redirects to live NOC Dashboard (`2,842` sites, `42` clusters) |
| **4** | RBAC Role Enforcement | Sign in as `viewer` (`Viewer@2026`) | Can view KPIs; Admin/Acknowledge mutations are rejected (`403`) |
| **5** | Persistence Check | Acknowledge an alarm in UI, refresh page | Alarm stays `Acknowledged` from PostgreSQL |

---

## Rollback & Clean Teardown Procedures (Stop Cloud Billing)

| Track | Command to Cleanly Tear Down Environment |
| :--- | :--- |
| **Track 1 (Azure VMs)** | `cd "c:\MY_LAB\telco project\environment\dev" && terraform destroy -var-file="dev.tfvars"` |
| **Track 2A (Local Docker)** | `cd "c:\MY_LAB\telco project" && docker compose down -v` |
| **Track 3 (Kubernetes App Only)** | `kubectl delete namespace nexus5g` |
| **Track 3 (Full AKS / EKS Cluster)** | **Azure:** `az group delete -n RG-aks-dev --yes --no-wait` \| **AWS:** `eksctl delete cluster --name eks-nexus5g-dev --region ap-south-1` |

---

## Production Enterprise Hardening Roadmap (Beyond Dev/Lab MVP)

Before promoting from Dev/Demo to regulated enterprise production, apply these 5 upgrades:
1. **TLS / HTTPS Termination (`:443`):** Terminate TLS using Azure Application Gateway / Let's Encrypt Certbot (VMs) or Kubernetes Ingress + `cert-manager` (AKS/EKS) instead of plain HTTP `:80`.
2. **SSH Key Auth + Azure Bastion:** Replace VM password SSH authentication with SSH key pairs and move management port `22` behind Azure Bastion / VPN rather than `0.0.0.0/0`.
3. **Managed Secrets Store:** Store `DATABASE_URL`, `JWT_SECRET`, and registry credentials in **Azure Key Vault** / **AWS Secrets Manager** instead of `.env` or inline demo strings.
4. **Managed Database PaaS:** Swap self-hosted PostgreSQL VM/StatefulSet for **Azure Database for PostgreSQL Flexible Server** or **Amazon RDS Multi-AZ** with automated backups.
5. **Centralized Observability:** Ship `journald` / container logs and metrics to **Azure Monitor + Log Analytics** or **Prometheus + Grafana** with SLO alert thresholds.

---

## Quick Troubleshooting Across All Tracks

| Problem | Simple Fix |
| :--- | :--- |
| **`infra` pipeline fails with storage not found** | Run `.\scripts\bootstrap-azure-backend.ps1` once locally and re-run |
| **`infra` pipeline fails: `terraform: command not found`** | Install Terraform CLI (`1.11.1+`) on the agent host or switch to Track 1B |
| **App pipelines fail at SSH / Pool not found** | Confirm ADO Agent Pool name & 3 SSH Service Connections match YAML `pool:` / `sshEndpoint:`, user `azureadmin`, Port `22` |
| **Browser shows `502 Bad Gateway` (VMs or K8s)** | Check Backend health: `sudo systemctl status nexus5g-api` (VM) or `kubectl logs -n nexus5g deploy/nexus5g-api` (K8s) |
| **K8s `nexus5g-db-0` stuck in `Pending`** | Verify `kubectl get sc`: AKS uses `managed-csi`; AWS EKS requires `aws-ebs-csi-driver` add-on with `AmazonEKS_EBS_CSI_DriverRole` |
| **K8s Backend `CrashLoopBackOff` on DB connection** | Confirm `nexus5g-db-0` is `1/1 Running` first and `nexus5g-secrets` has `nexus5g-db.nexus5g.svc.cluster.local:5432` |

---

## Notes & Exceptional Cases

1. **`scripts/bootstrap-azure-backend.ps1` vs. `infra-dev.yml`:** Run `.\scripts\bootstrap-azure-backend.ps1` once in local PowerShell before `infra-dev.yml`. Never click `.ps1` in Azure DevOps browser. `infra-dev.yml` only stores state inside your remote backend storage account.
2. **`docker-compose.yml` Scope:** None of the 4 Azure DevOps VM pipelines use Docker. Use `docker-compose.yml` strictly for Track 2A local testing.
3. **Azure Repos Starter Files:** Always uncheck **"Add a README"** and keep **".gitignore: None"**. If created accidentally (`rejected (fetch first)`), use `git push -u origin main --force` once on that brand-new repo.
4. **10-vCPU Quota Across `dev`, `qa`, `prod` (VMs):** Each environment deploys 3 `Standard_D2als_v6` VMs (**6 vCPUs**). Deploy 1 environment at a time or request a vCPU quota increase in Azure Portal.
5. **Switching App Pipelines Across Environments (`dev`, `qa`, `prod`):** Update your 3 SSH Service Connections to the target environment's VM Public IPs & passwords (`Telco@9113#Qa1` / `Telco@9113#Prod`), and override `DB_PRIVATE_IP` (`10.20.3.10` QA / `10.30.3.10` Prod) and `BACKEND_PRIVATE_IP` (`10.20.2.10` QA / `10.30.2.10` Prod).
