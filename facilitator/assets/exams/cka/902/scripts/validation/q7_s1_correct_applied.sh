#!/bin/bash
kubectl -n backend get netpol backend-allow-c >/dev/null 2>&1 || { echo "least permissive policy not applied"; exit 1; }
kubectl -n backend get netpol backend-allow-c -o json | jq -e '.spec.ingress[0].from[0].podSelector.matchLabels.app=="frontend" and .spec.ingress[0].ports[0].port==8080' >/dev/null || { echo "policy was modified"; exit 1; }
