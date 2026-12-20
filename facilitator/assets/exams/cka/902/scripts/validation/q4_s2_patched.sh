#!/bin/bash
kubectl -n priority get deploy busybox-logger -o json 2>/dev/null | jq -e '.spec.template.spec.priorityClassName=="high-priority" and .status.readyReplicas==1 and .status.updatedReplicas==1' >/dev/null || exit 1
kubectl -n priority get pods -l app=busybox-logger -o json | jq -e 'any(.items[]; .status.phase=="Running" and .spec.priority==741999)' >/dev/null
