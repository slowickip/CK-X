#!/bin/bash
kubectl get node controlplane -o json | jq -e 'any(.spec.taints[]; .key=="dedicated" and .value=="infra" and .effect=="NoSchedule")
 and any(.spec.taints[]; .key=="node-role.kubernetes.io/control-plane")' >/dev/null || { echo "taints were removed"; exit 1; }
