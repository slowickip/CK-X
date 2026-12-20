#!/bin/bash
ssh node01 'test -f /opt/burst/q8.broken' </dev/null || { echo "break script was never run"; exit 1; }
kubectl get node node01 -o json | jq -e 'any(.status.conditions[]; .type=="Ready" and .status=="True")' >/dev/null || { echo "node01 not Ready"; exit 1; }
