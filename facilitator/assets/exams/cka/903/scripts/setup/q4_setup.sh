#!/bin/bash
# Q4 taints/tolerations: extra taint on the control plane
kubectl taint node controlplane dedicated=infra:NoSchedule --overwrite
kubectl create namespace infra --dry-run=client -o yaml | kubectl apply -f -
echo "q4 setup done"
