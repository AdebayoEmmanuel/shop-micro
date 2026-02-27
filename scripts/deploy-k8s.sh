#!/bin/bash

# This script deploys the ShopMicro application to a Kubernetes cluster.

# Set the namespace
NAMESPACE="shopmicro"

# Apply the namespace
kubectl apply -f k8s/namespace.yaml

# Apply secrets and configmaps
kubectl apply -f k8s/secrets.yaml
kubectl apply -f k8s/configmaps.yaml

# Deploy PostgreSQL
kubectl apply -f k8s/postgres.yaml

# Deploy Redis
kubectl apply -f k8s/redis.yaml

# Deploy backend service
kubectl apply -f k8s/backend.yaml

# Deploy ML service
kubectl apply -f k8s/ml-service.yaml

# Deploy frontend service
kubectl apply -f k8s/frontend.yaml

# Apply Ingress
kubectl apply -f k8s/ingress.yaml

# Apply Horizontal Pod Autoscaler
kubectl apply -f k8s/hpa.yaml

echo "Deployment to Kubernetes completed."