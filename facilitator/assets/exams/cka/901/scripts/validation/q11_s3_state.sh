#!/bin/bash
kubectl get node controlplane -o json | jq -e '(.spec.unschedulable//false)==false and any(.status.conditions[]; .type=="Ready" and .status=="True")' >/dev/null || { echo "controlplane not Ready or still cordoned"; exit 1; }
kubectl get node node01 -o jsonpath='{.status.nodeInfo.kubeletVersion}' | grep -q '^v1\.37\.' || { echo "node01 must stay on 1.37"; exit 1; }
exit 0
