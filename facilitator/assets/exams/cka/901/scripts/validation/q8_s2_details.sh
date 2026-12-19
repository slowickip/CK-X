#!/bin/bash
kubectl -n ops get ds node-agent -o json 2>/dev/null | jq -e '
 .spec.template.metadata.labels.app=="node-agent" and .spec.template.metadata.labels.component=="logging"
 and .spec.template.spec.containers[0].resources.requests.cpu=="10m"
 and .spec.template.spec.containers[0].resources.requests.memory=="16Mi"' >/dev/null
