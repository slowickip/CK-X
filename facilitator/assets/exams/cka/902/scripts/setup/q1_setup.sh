#!/bin/bash
# Q1 helm template without CRDs
mkdir -p /tmp/exam/q1 && chmod 777 /tmp/exam/q1
helm repo remove argo >/dev/null 2>&1 || true
kubectl create namespace argocd --dry-run=client -o yaml | kubectl apply -f -
echo "q1 setup done"
