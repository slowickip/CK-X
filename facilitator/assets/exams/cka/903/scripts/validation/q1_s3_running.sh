#!/bin/bash
kubectl -n resources get deploy wordpress -o json 2>/dev/null | jq -e '.spec.replicas==3 and .status.readyReplicas==3 and .status.updatedReplicas==3' >/dev/null
