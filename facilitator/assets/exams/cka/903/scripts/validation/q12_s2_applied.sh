#!/bin/bash
kubectl -n staging get deploy stg-cache -o json 2>/dev/null | jq -e '.status.readyReplicas==2 and .spec.template.spec.containers[0].resources.limits.memory=="128Mi"' >/dev/null || exit 1
kubectl -n staging get svc stg-cache -o json 2>/dev/null | jq -e '.spec.selector.app=="cache"' >/dev/null
