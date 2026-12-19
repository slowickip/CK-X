#!/bin/bash
# Q8 DaemonSet tolerations (kubeadm control plane already carries the NoSchedule taint)
kubectl create namespace ops --dry-run=client -o yaml | kubectl apply -f -
echo "q8 setup done"
