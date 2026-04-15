# US Visa Approval Prediction - Step-by-Step Execution Guide

Follow these steps to set up, train, and deploy the project from scratch.

## 1. Environment Setup

```bash
# Clone the project (if not already done)
git clone <your-repo-url>
cd MLOPs-Production-Ready-Machine-Learning-Project

# Create a virtual environment
conda create -n visa python=3.11 -y
conda activate visa

# Install dependencies
pip install -r requirements.txt
```

## 2. Local Training Pipeline

```bash
# Set up your MongoDB URL (Required for data ingestion)
export MONGODB_URL="your-mongodb-connection-string"

# Run the training pipeline
# This will ingest data from MongoDB, transform it, and train the model.
python train.py
```
*Artifacts will be saved in `artifact/latest/`.*

## 3. Data & Model Versioning (DVC)

```bash
# 1. Initialize DVC
dvc init

# 2. Configure S3 Remote (Replace with your bucket)
dvc remote add -d s3-remote s3://us-visa-model-bucket-mlops/dvcstore
dvc remote modify s3-remote access_key_id <YOUR_KEY>
dvc remote modify s3-remote secret_access_key <YOUR_SECRET>

# 3. Track the trained model
dvc add artifact/latest/model_trainer/trained_model/model.pkl

# 4. Push to S3
dvc push
```

## 4. Local API & GUI Testing

```bash
# Launch the FastAPI app
python api.py

# Access via GUI:
# Open http://localhost:8080 in your browser.

# Access via API (CURL):
curl -X POST http://localhost:8080/predict \
  -H "Content-Type: application/json" \
  -d '{
    "continent": "Asia",
    "education_of_employee": "Post-Graduation",
    "has_job_experience": "Yes",
    "requires_job_training": "No",
    "no_of_employees": 500,
    "company_age": 10,
    "region_of_employment": "West",
    "prevailing_wage": 120000,
    "unit_of_wage": "Year",
    "full_time_position": "Y"
  }'
```

## 5. Dockerization

```bash
# 1. Build the Docker Image
docker build -t us-visa-app .

# 2. Run the Container Locally
docker run -p 8080:8080 -e MONGODB_URL="your-mongodb-url" us-visa-app

# 3. Tag and Push to ECR (For Cloud Deployment)
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin <YOUR_ECR_REPO_URI>

# Tag
docker tag us-visa-app:latest <YOUR_ECR_REPO_URI>:latest

# Push
docker push <YOUR_ECR_REPO_URI>:latest
```

## 6. Kubernetes & KServe Deployment


### Create Cluster (KIND)
```bash
# Create local cluster
kind create cluster --config scripts/kind-config.yaml --name us-visa-cluster
```

### Setup Security & Service Account
```bash
# 1. Open k8s/serviceaccount.yaml and add your AWS Credentials.
# 2. Apply the manifest
kubectl apply -f k8s/serviceaccount.yaml
```

### Deploy Inference Service
```bash
# Deploy to KServe
kubectl apply -f k8s/inference.yaml

# Check status (Wait for READY status to be True)
kubectl get inferenceservice -n us-visa -w
```

## 6. GitOps with ArgoCD

```bash
# 1. Install ArgoCD on your cluster
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-cd/stable/manifests/install.yaml

# 2. Deploy the ArgoCD Application manifest
kubectl apply -f argocd/application.yaml

# 3. Monitor sync status in ArgoCD UI
# Port-forward to UI: kubectl port-forward svc/argocd-server -n argocd 8080:443
```

## 7. Automated CI/CD (GitHub Actions)

1. Push your code to the `main` or `cicd` branch.
2. The GitHub Action will:
   - Re-train the model.
   - Push the new `.pkl` file to S3.
   - Automatically update `k8s/inference.yaml` in your repo.
3. ArgoCD will catch the change and update the KServe deployment automatically.

---
**Congratulations!** You have successfully executed a full MLOps lifecycle.

## 9. Model Monitoring (Drift Detection)

The project automatically generates a visual data drift report during validation.

1.  **Generate Report**: Run the training pipeline (`python train.py`).
2.  **View Dashboard**:
    - Start the API: `python api.py`.
    - Open your browser to `http://localhost:8080/monitoring`.
3.  **Analysis**: Review the Evidently dashboard to identify any feature drift between your training and testing datasets.

## 10. Infrastructure Monitoring (Prometheus & Grafana)

To monitor cluster health and application performance (latency, requests, errors):

### 1. Install Prometheus
```bash
# Add prometheus helm repo
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts
helm repo update

# Install Prometheus in monitoring namespace
kubectl create namespace monitoring
helm install prometheus prometheus-community/prometheus --namespace monitoring
```

### 2. Install Grafana
```bash
# Add grafana helm repo
helm repo add grafana https://grafana.github.io/helm-charts
helm repo update

# Install Grafana
helm install grafana grafana/grafana --namespace monitoring
```

### 3. Access Monitoring
- **Prometheus**: `kubectl port-forward -n monitoring svc/prometheus-server 9090:80`
- **Grafana**:
  - Get password: `kubectl get secret --namespace monitoring grafana -o jsonpath="{.data.admin-password}" | base64 --decode ; echo`
  - Port-forward: `kubectl port-forward -n monitoring svc/grafana 3000:80`
  - Access at `http://localhost:3000` (User: `admin`).

### 4. Application Metrics
The API now exposes Prometheus metrics at `http://localhost:8080/metrics`. You can add this as a data source in Grafana to visualize API performance.


