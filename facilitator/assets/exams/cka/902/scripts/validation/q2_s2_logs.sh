#!/bin/bash
kubectl -n blog get deploy wordpress -o json | jq -e '.status.readyReplicas==1 and .status.updatedReplicas==1 and .status.replicas==1' >/dev/null || { echo "rollout not finished"; exit 1; }
kubectl -n blog logs deploy/wordpress -c sidecar --tail=20 2>/dev/null | grep -q 'wordpress request served' || { echo "sidecar does not stream the log"; exit 1; }
exit 0
