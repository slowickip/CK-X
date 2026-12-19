#!/bin/bash
J=$(kubectl -n kz-prod get deploy api -o json 2>/dev/null) || exit 1
echo "$J" | jq -e '.spec.replicas==3 and .status.readyReplicas==3
 and .spec.template.spec.containers[0].image=="nginx:1.27-alpine"
 and .metadata.labels.env=="prod" and .spec.template.metadata.labels.env=="prod"' >/dev/null
