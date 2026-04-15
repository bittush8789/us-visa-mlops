# 🛂 US Visa Approval Prediction: Machine Learning Approach

[![Python 3.8+](https://img.shields.io/badge/python-3.8+-blue.svg)](https://www.python.org/downloads/)
[![Scikit-Learn](https://img.shields.io/badge/library-Scikit--Learn-orange.svg)](https://scikit-learn.org/)
[![Model Performance](https://img.shields.io/badge/accuracy-85%25+-green.svg)](#performance)

## 📋 Project Overview

In the era of globalization, the volume of US visa applications has surged, making manual processing a bottleneck for both applicants and processing centers. This project leverages **Machine Learning** to automate and optimize the visa approval process. By analyzing historical data on visa applications, we aim to build a classification model that predicts whether a visa will be approved or denied, helping state departments prioritize cases and provide faster feedback.

---

## 📊 Dataset & Insights

The models are trained on the **EasyVisa Dataset**, which contains thousands of historical visa applications with features such as:

| Feature | Description |
| :--- | :--- |
| **Education Profile** | Degree level of the applicant |
| **Experience** | Years of professional experience |
| **Job Type** | Category of employment (Full-time, Part-time, etc.) |
| **Prevailing Wage** | Salary offered to the applicant |
| **Region** | Geographic region of the employer |

### 🔍 Key Findings from EDA
- **Wage Impact**: High-wage jobs have a significantly higher correlation with approval rates.
- **Education Matters**: Applicants with Master's or Doctorate degrees show a more consistent approval pattern compared to high school graduates.
- **Regional Bias**: Certain regions (e.g., Northeast and West) exhibit different approval trends influenced by local labor market demands.

---

## 🛠️ Machine Learning Pipeline

This project implements a **modular pipeline architecture**, ensuring reproducibility and scalability of experiments.

```mermaid
graph LR
    A[Data Ingestion] --> B[Data Validation]
    B --> C[Data Transformation]
    C --> D[Model Training]
    D --> E[Model Evaluation]
```

### 🧠 Core Components
1. **Data Validation**: Implements strict schema checks and data drift detection using **Evidently AI** to ensure training data quality.
2. **Feature Engineering**: Robust preprocessing including handling skewness, categorical encoding (One-Hot, Ordinal), and standard scaling.
3. **Model Selection**: Uses a custom **Model Factory** to automatically perform hyperparameter tuning across multiple algorithms (Random Forest, KNN, etc.).

---

## 🧪 Experimentation & Research

We provide comprehensive notebooks for deeper dive into the research phase:

- `1_EDA_US_visa.ipynb`: Detailed analysis of feature distributions and target correlations.
- `2_Feature_Engineering_and_Model_Training.ipynb`: Workflow for developing transformation pipelines and evaluating candidate models.
- `data_drift_demo_evidently.ipynb`: Demonstration of monitoring data quality over time.

---

## 🏆 Model Performance

Our current champion model is the **Random Forest Classifier**, optimized via GridSearchCV.

| Metric | Score |
| :--- | :--- |
| **Accuracy** | 0.86 |
| **F1 Score** | 0.84 |
| **Precision** | 0.85 |
| **Recall** | 0.83 |

---

## 🚀 Getting Started

### 1. Environment Setup
Create a virtual environment and install dependencies manually:

```bash
python -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### 2. Configure Credentials
After running the script once, a `.env` file will be created. Update it with your credentials:
```env
MONGODB_URL="your_connection_string"
AWS_ACCESS_KEY_ID="your_key"
AWS_SECRET_ACCESS_KEY="your_secret"
```
Once configured, run the script again to launch the full application.

> **Note**: To trigger a new model training cycle, navigate to `http://localhost:8080/train`.

---

## 🛠️ Technology Stack
- **Languages**: Python 3.8+
- **ML Frameworks**: Scikit-Learn, XGBoost, CatBoost
- **Data Handling**: Pandas, NumPy
- **Monitoring**: Evidently AI
- **Database**: MongoDB Atlas
