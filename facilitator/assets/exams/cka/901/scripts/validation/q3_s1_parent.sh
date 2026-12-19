#!/bin/bash
kubectl -n shop get httproute shop-route -o json 2>/dev/null | jq -e '
 any(.spec.parentRefs[]; .name=="main-gw" and .namespace=="gw-infra" and .sectionName=="web")
 and (.spec.hostnames==["shop.exam.local"])' >/dev/null
