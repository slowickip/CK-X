#!/bin/bash
ssh node01 'test -f /opt/burst/q8.broken' </dev/null || { echo "break script was never run"; exit 1; }
kubectl get node node01 -o json | jq -e 'any(.status.conditions[]; .type=="Ready" and .status=="True")' >/dev/null || { echo "node01 not Ready"; exit 1; }
# Ready alone can be stale while the controller-manager is down: require a fresh kubelet lease
R=$(kubectl -n kube-node-lease get lease node01 -o jsonpath='{.spec.renewTime}' 2>/dev/null)
[ -n "$R" ] && [ $(( $(date +%s) - $(date -d "$R" +%s) )) -lt 60 ] || { echo "node01 kubelet is not heartbeating (stale Ready)"; exit 1; }
