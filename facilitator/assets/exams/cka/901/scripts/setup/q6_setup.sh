#!/bin/bash
# Q6 PriorityClass + affinity
for n in $(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o name); do
  kubectl label $n tier=compute --overwrite
done
kubectl create namespace sched --dry-run=client -o yaml | kubectl apply -f -
echo "q6 setup done"
