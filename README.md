# US Visa Approval Prediction - MLOps Pipeline

A production-ready demonstration of MLOps practices for a US Visa approval prediction model.

## Project Architecture

```mermaid
graph TD
    subgraph "Data & Development"
        DB[(MongoDB)] -->|Ingest| Train[Training Pipeline]
        Train -->|Artifacts| DVC[DVC Tracking]
        DVC -->|Store| S3[AWS S3]
    end

    subgraph "CI/CD Pipeline (GitHub Actions)"
        Code[Git Push] --> Actions{GitHub Actions}
        Actions -->|Train| Train
        Actions -->|Build| Docker[Docker Build]
        Docker -->|Push| ECR[AWS ECR]
        Actions -->|Update| Manifests[K8s Manifests]
    end

    subgraph "GitOps & Deployment (ArgoCD)"
        Manifests -->|Trigger| Argo[ArgoCD Sync]
        Argo -->|Deploy| K8s[Kubernetes Cluster]
        K8s -->|Serve| KServe[KServe Inference]
        KServe -->|Predict| UI[FastAPI Web/API]
    end

    subgraph "Monitoring & Observability"
        UI -->|Drift| Evid[Evidently AI]
        K8s -->|Metrics| Prom[Prometheus]
        Prom -->|Visual| Graf[Grafana]
    end
```

## What Does This Model Do?


**Real-World Example:**

Imagine you are an HR Lead at a global tech company processing thousands of work visa applications (like H1-B) every year. Some applications are straightforward, while others are high-risk and might be denied, causing project delays. This model predicts whether a visa application will be **Certified** or **Denied**.

**Example Applicant:**
- **John Doe** from India
- **Education:** PhD in Computer Science
- **Job Experience:** Yes (5 years)
- **Company Employees:** 50,000 (Big Tech)
- **Prevailing Wage:** $120,000/year
- **Full-time Position:** Yes

**Model Prediction:**
```json
{
  "visa_status": "Approved"
}
```

**Translation:** John has a **high probability of visa approval**. Why? His high education level (PhD), work experience, and competitive salary at a large, established company are strong indicators of success. Your company can now:
- Automate approvals for low-risk candidates.
- Flag high-risk applications for manual legal review.
- Reduce overall processing time and legal costs.

**The model looks at patterns** like:
- **Education Level** → Higher education (Master's/PhD) increases approval odds.
- **Prevailing Wage** → Salaries matching market standards are more likely to be certified.
- **Company Size** → Larger companies often have established track records with immigration.
- **Job Experience** → Previous experience reduces the risk of denial.

This helps organizations **optimize their immigration strategy** and ensure a higher success rate for their global talent!

## Project Structure

```
us-visa-mlops/
├── us_visa/                   # Core application package
├── train.py                   # Train the model (Pipeline entry)
├── api.py                     # FastAPI inference server (UI + REST)
├── requirements.txt           # Python dependencies
├── Dockerfile                 # Container image
├── dvc.yaml                   # DVC configuration
├── k8s/
│   ├── serviceaccount.yaml    # Secret and ServiceAccount for S3
│   └── inference.yaml         # KServe inference service
├── .github/workflows/
│   └── main.yaml              # GitHub Actions CI/CD
└── argocd/
    └── application.yaml       # ArgoCD application
```

## Testing the Application

You can test the US Visa prediction model using two different methods depending on your needs:

### 1. Interactive Dashboard (GUI)
Best for human users and manual review.
- **How to run**: `python api.py`
- **Access**: Open `http://localhost:8080` in your browser.
- **Instructions**: Simply fill out the form (continent, education, company age, etc.) and hit **Predict**. The result will be displayed visually on the screen.

### 2. Programmatic API (CURL)
Best for developers, automation, and verifying the KServe deployment.
- **Local Test**:
```bash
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
- **KServe Deployment Test**:
(After port-forwarding to your KServe cluster)
```bash
curl -X POST http://localhost:8080/v1/models/us-visa-predictor:predict \
  -H "Content-Type: application/json" \
  -d '{"instances": [["Asia", "Post-Graduation", "Yes", "No", 500, 10, "West", 120000, "Year", "Y"]]}'
```

## MLOps Pipeline Steps

### 1. Initial Setup

```bash
# Install dependencies
pip install -r requirements.txt

# Run training pipeline locally
python train.py

# Test API locally
python api.py
# Visit http://localhost:8080/docs
```

### 2. DVC Setup (Data Version Control)

```bash
# Initialize DVC
dvc init

# Configure S3 remote
dvc remote add -d s3-remote s3://us-visa-model-bucket-mlops/dvcstore

# Track model with DVC
dvc add artifact/latest/model_trainer/trained_model/model.pkl

# Push to S3
dvc push
```

### 3. Push Model to S3

After training the model and setting up DVC:

```bash
# Configure AWS credentials
export AWS_ACCESS_KEY_ID=your-key
export AWS_SECRET_ACCESS_KEY=your-secret
export AWS_DEFAULT_REGION=us-east-1

# Push model to S3 directly (via CI/CD logic)
aws s3 cp artifact/latest/model_trainer/trained_model/model.pkl s3://us-visa-model-bucket-mlops/models/model.pkl
```

### 4. Kubernetes with KIND

```bash
# Create KIND cluster
kind create cluster --config scripts/kind-config.yaml --name us-visa-cluster
```

### 5. KServe Setup

```bash
# Install KServe dependencies and controller
kubectl apply -f https://github.com/kserve/kserve/releases/download/v0.11.0/kserve.yaml

# Create namespace and ServiceAccount for S3 access
kubectl apply -f k8s/serviceaccount.yaml

# Deploy inference service
kubectl apply -f k8s/inference.yaml

# Check status
kubectl get inferenceservice -n us-visa
```

### 6. Test KServe Inference

```bash
# Port-forward to the predictor
kubectl port-forward -n us-visa service/us-visa-predictor-predictor-default 8080:80

# Test prediction with curl
curl -X POST http://localhost:8080/v1/models/us-visa-predictor:predict \
  -H "Content-Type: application/json" \
  -d '{
    "instances": [
      ["Asia", "Post-Graduation", "Yes", "No", 500, 10, "West", 120000, "Year", "Y"]
    ]
  }'
```

### 7. GitHub Actions (CI/CD)

**Required Secrets:**
- `AWS_ACCESS_KEY_ID`
- `AWS_SECRET_ACCESS_KEY`
- `MONGODB_URL`

**Pipeline Flow:**
1. Checkout code
2. Install dependencies
3. Train model (`train.py`)
4. Push model to S3 directly
5. Update `inference.yaml` with new S3 model path
6. Commit changes (triggers ArgoCD)

### 8. ArgoCD (GitOps)

```bash
# Deploy ArgoCD application
kubectl apply -f argocd/application.yaml
```

## Complete MLOps Workflow

1. **Developer pushes code** → GitHub
2. **GitHub Actions triggered:**
   - Trains new model
   - Pushes model to S3
   - Updates `inference.yaml`
3. **ArgoCD detects change** in Repo
4. **ArgoCD syncs** → Deploys new InferenceService to Kubernetes
5. **KServe serves** the updated model

## API Usage (REST)

```bash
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

## Key Components

- **DVC**: Version control for model artifacts.
- **KServe**: Serverless ML inference on Kubernetes.
- **ArgoCD**: GitOps continuous deployment.
- **KIND**: Local Kubernetes engine.

## Model Monitoring

This project uses **Evidently AI** to monitor data drift.
- **How to view**: Access `http://localhost:8080/monitoring` after running the training pipeline.
- **Features**: Visual representation of feature distributions, statistical tests for drift, and dataset health metrics.

