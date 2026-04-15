#!/bin/bash

# Setup KIND cluster
echo "Creating KIND cluster..."
kind create cluster --config scripts/kind-config.yaml --name mlops-cluster

# Install KServe dependencies (Cert Manager, Istio, Knative)
echo "Installing KServe dependencies..."
# This is a simplified version; in production, you'd use official Helm charts or operator
kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.11.0/cert-manager.yaml
# Wait for cert-manager
kubectl wait --for=condition=Available deployment --all -n cert-manager --timeout=300s

# Install KServe
echo "Installing KServe..."
kubectl apply -f https://github.com/kserve/kserve/releases/download/v0.10.0/kserve.yaml

# Create namespace
kubectl create namespace kserve-test

echo "Setup complete. Please configure your AWS credentials in k8s/sa-s3.yaml and apply it."
