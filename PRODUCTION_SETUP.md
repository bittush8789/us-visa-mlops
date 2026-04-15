# Production Tooling & Deployment Guide

This guide provides isolated, step-by-step instructions for each tool used in the US Visa MLOps pipeline.

---

## 🛠 1. Environment & Dependencies
**Purpose:** Prepare the local system for development.

```bash
# Create and activate environment
conda create -n visa python=3.11 -y
conda activate visa

# Install all project requirements
pip install -r requirements.txt
```

---

## 📦 2. Docker: Containerization
**Purpose:** Package the application for consistent deployment.

### Build and Run Locally
```bash
# Build the image
docker build -t us-visa-app .

# Run the container (Local Test)
docker run -p 8080:8080 -e MONGODB_URL="your_url" us-visa-app
```

### Push to AWS ECR
```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <YOUR_ECR_URI>

# Tag and Push
docker tag us-visa-app:latest <YOUR_ECR_URI>:latest
docker push <YOUR_ECR_URI>:latest
```

---

## 🗂 3. DVC: Data & Model Versioning
**Purpose:** Track large files in S3 without bloating Git.

```bash
# 1. Initialize
dvc init

# 2. Add S3 Remote
dvc remote add -d s3-remote s3://your-bucket/dvcstore
dvc remote modify s3-remote access_key_id <KEY>
dvc remote modify s3-remote secret_access_key <SECRET>

# 3. Version the Model
dvc add artifact/latest/model_trainer/trained_model/model.pkl

# 4. Push to Cloud
dvc push
```

---

## ☸️ 4. Kubernetes: KServe & Infrastructure
**Purpose:** Scalable, serverless ML inference.

### Cluster Setup (KIND)
```bash
kind create cluster --config scripts/kind-config.yaml --name us-visa-cluster
```

### KServe & Security Setup
```bash
# 1. Deploy Namespace & Secrets
kubectl apply -f k8s/serviceaccount.yaml

# 2. Deploy InferenceService
kubectl apply -f k8s/inference.yaml

# 3. Verify Deployment
kubectl get inferenceservice -n us-visa
```

---

## 🐙 5. ArgoCD: GitOps Automation
**Purpose:** Automatically sync Git changes to Kubernetes.

```bash
# 1. Install ArgoCD
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# 2. Deploy Project Application
kubectl apply -f argocd/application.yaml

# 3. Access UI
kubectl port-forward svc/argocd-server -n argocd 8080:443
```

---

## 📊 6. Monitoring: Prometheus & Grafana
**Purpose:** Track system performance and latency.

### Installation via Helm
```bash
# Prometheus
helm install prometheus prometheus-community/prometheus --namespace monitoring --create-namespace

# Grafana
helm install grafana grafana/grafana --namespace monitoring
```

### Viewing Metrics
```bash
# Access Prometheus UI
kubectl port-forward -n monitoring svc/prometheus-server 9090:80

# Access Grafana UI
kubectl port-forward -n monitoring svc/grafana 3000:80
```

---

## 🔍 7. Model Health: Evidently AI
**Purpose:** Detect data drift and statistical changes.

```bash
# 1. Generate Drift Report
python train.py

# 2. View Visual Dashboard
# Open http://localhost:8080/monitoring after starting the API
```

---

## 🤖 8. CI/CD: GitHub Actions
**Purpose:** Automate the entire "Train -> Push -> Deploy" loop.

### Actions Taken on Push to `main` or `cicd`:
1. **Train**: Runs `python train.py`.
2. **Push**: Uploads new model to S3.
3. **Manifest**: Updates `k8s/inference.yaml` with the new S3 URI.
4. **GitOps**: Commits changes to trigger ArgoCD.

---
*End of Tooling Guide.*
