#!/bin/bash
kubectl -n orders get deploy orders-api -o json | jq -e '.spec.template.metadata.labels=={"app":"orders-api","tier":"backend"} and .spec.template.spec.containers[0].ports[0].name=="http"' >/dev/null || { echo "Deployment was changed"; exit 1; }
kubectl -n orders get svc orders -o json | jq -e '.spec.ports[0].port==8080' >/dev/null
