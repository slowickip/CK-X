#!/bin/bash
N=$(kubectl get nodes --no-headers | wc -l)
kubectl -n ops get ds node-agent -o json 2>/dev/null | jq -e --argjson n $N '
 .status.desiredNumberScheduled==$n and .status.numberReady==$n
 and .spec.template.spec.containers[0].image=="busybox:1.36"' >/dev/null
