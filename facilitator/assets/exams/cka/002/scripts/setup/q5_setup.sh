#!/bin/bash
set -e

# Create namespace
kubectl create namespace scheduling --dry-run=client -o yaml | kubectl apply -f -

# Ensure the target node exists (kubeadm already sets kubernetes.io/hostname)
kubectl get node node02 >/dev/null

echo "Setup completed for Question 5" 