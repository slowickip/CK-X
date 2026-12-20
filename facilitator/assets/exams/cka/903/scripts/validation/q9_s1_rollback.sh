#!/bin/bash
kubectl -n ops-b get deploy api-gw -o json 2>/dev/null | jq -e '.spec.template.spec.containers[0].image=="nginx:1.26-alpine" and .spec.replicas==4 and .status.readyReplicas==4 and .status.updatedReplicas==4' >/dev/null
