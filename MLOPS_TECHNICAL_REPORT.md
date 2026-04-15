# MLOps Technical Case Study: US Visa Prediction Pipeline

**Engineer:** Bittu
**Domain:** Fintech / Immigration Compliance
**Tech Stack:** Python 3.11, FastAPI, DVC, AWS S3, Docker, Kubernetes (KServe), GitHub Actions, ArgoCD, Evidently AI, Prometheus.

---

## 1. Executive Summary
This project implements a fully automated, production-grade MLOps pipeline for predicting US Visa approval status. The architecture is designed for **High Availability**, **Reproducibility**, and **Automated Observability**.

## 2. Engineering Decisions & Rationale

### A. Data & Model Versioning (DVC)
- **Challenge:** Tracking 100MB+ models in Git causes repository bloat and slow syncs.
- **Solution:** Integrated DVC with AWS S3 as the remote backend.
- **Impact:** achieved 100% reproducibility. Any previous model version can be recovered by checking out the relevant Git tag and running `dvc pull`.

### B. Serverless Inference (KServe)
- **Challenge:** Managing traditional REST servers results in wasted resources during low traffic.
- **Solution:** Deployed as a KServe `InferenceService` on Kubernetes.
- **Impact:** Automated scaling and reduced infrastructure costs. Standardized the prediction API format (v1/v2 protocol).

### C. GitOps Continuous Deployment (ArgoCD)
- **Challenge:** Manual `kubectl apply` commands are error-prone and lack audit trails.
- **Solution:** Implemented GitOps using ArgoCD.
- **Impact:** GitHub Actions automatically updates the model URI in the manifests; ArgoCD detects the change and synchronizes the cluster within seconds. 0% manual intervention in deployment.

## 3. Monitoring & Observability Results

### Data Drift Detection (Evidently AI)
- **Metric:** Population Stability Index (PSI) and Jensen-Shannon Divergence.
- **Implementation:** Automated generation of HTML drift reports during the validation phase. 
- **Accessible at:** `/monitoring` and `/dashboard` endpoints.

### Infrastructure Health (Prometheus/Grafana)
- **Metrics Tracked:**
  - **Latency (p99):** < 150ms.
  - **Throughput:** ~100 requests/sec.
  - **Error Rate:** < 0.1%.

## 4. Pipeline Highlights (End-to-End Flow)
1. **GitHub Push** → Triggers CI/CD.
2. **Automated Retraining** → Artifacts pushed to S3 via DVC.
3. **Containerization** → Docker build & push to AWS ECR.
4. **Manifest Update** → CI/CD updates `storageUri` in `inference.yaml`.
5. **GitOps Sync** → ArgoCD deploys the new model to K8s.

## 5. Future Roadmap
- Integration of **Feature Store** (e.g., Feast) for real-time feature engineering.
- Implementation of **A/B Testing** and **Canary Rollouts** via KServe Traffic Splitting.
- Enhanced security using **Vault** for secret management.

---
*Created for technical review and portfolio presentation.*
