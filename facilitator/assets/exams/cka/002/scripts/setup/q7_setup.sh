#!/bin/bash
set -e

# Create namespace if not exists (reusing scheduling namespace from Q5)
kubectl create namespace scheduling --dry-run=client -o yaml | kubectl apply -f -

# Ensure the node exists
kubectl get node node01 || {
  echo "Required node node01 not found"
  exit 1
}

echo "Setup completed for Question 7" 