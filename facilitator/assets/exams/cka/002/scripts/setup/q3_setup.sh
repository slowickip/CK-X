#!/bin/bash
set -e

# Create namespace
kubectl create namespace manual-storage --dry-run=client -o yaml | kubectl apply -f -

# Create the hostPath directory on the target node
ssh node01 'sudo mkdir -p /mnt/data'


echo "Setup completed for Question 3" 