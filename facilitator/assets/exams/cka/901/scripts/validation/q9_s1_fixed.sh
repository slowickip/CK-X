#!/bin/bash
kubectl -n fixme get deploy web -o json 2>/dev/null | jq -e '
 .spec.replicas==3 and .status.readyReplicas==3 and .status.updatedReplicas==3
 and .metadata.labels=={"app":"web","tier":"frontend"}
 and .spec.template.metadata.labels=={"app":"web","tier":"frontend"}
 and .spec.template.spec.containers[0].image=="nginx:1.27-alpine"
 and .spec.template.spec.containers[0].readinessProbe!=null' >/dev/null
