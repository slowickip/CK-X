#!/bin/bash
# Q12 RBAC
kubectl create namespace cicd --dry-run=client -o yaml | kubectl apply -f -
echo "q12 setup done"
