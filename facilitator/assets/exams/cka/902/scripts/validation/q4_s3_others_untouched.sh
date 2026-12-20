#!/bin/bash
kubectl -n priority get deploy other-app -o json 2>/dev/null | jq -e '.spec.template.spec.priorityClassName==null' >/dev/null || { echo "other-app was changed"; exit 1; }
kubectl get pc team-gold -o jsonpath='{.value}' | grep -qx 742000
