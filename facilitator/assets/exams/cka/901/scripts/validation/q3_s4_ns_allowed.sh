#!/bin/bash
[ "$(kubectl get ns shop -o jsonpath='{.metadata.labels.gateway-access}')" = "allowed" ] || { echo "namespace shop not allowed by the Gateway listener"; exit 1; }
# Gateway must be unchanged
kubectl -n gw-infra get gateway main-gw -o json | jq -e '.spec.listeners[]|select(.name=="web")|.allowedRoutes.namespaces.from=="Selector"' >/dev/null
