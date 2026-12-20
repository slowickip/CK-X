#!/bin/bash
kubectl -n web get httproute web-route -o json 2>/dev/null | jq -e '
 any(.spec.parentRefs[]; .name=="web-gateway") and .spec.hostnames==["gateway.web.k8s.local"]
 and any(.spec.rules[]; ((.matches//[])==[] or any(.matches[]?; .path.value=="/" and ((.path.type//"PathPrefix")=="PathPrefix")))
   and any(.backendRefs[]?; .name=="web-service" and .port==80))' >/dev/null
