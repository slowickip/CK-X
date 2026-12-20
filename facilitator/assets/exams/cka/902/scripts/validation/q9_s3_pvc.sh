#!/bin/bash
kubectl -n storage get pvc cache-pvc -o json 2>/dev/null | jq -e '.status.phase=="Bound" and .spec.storageClassName=="low-latency" and .spec.resources.requests.storage=="100Mi"' >/dev/null || exit 1
kubectl -n storage get pod cache-pod -o json 2>/dev/null | jq -e '.status.phase=="Running" and any(.spec.volumes[]; .persistentVolumeClaim.claimName=="cache-pvc")
 and any(.spec.containers[0].volumeMounts[]; .mountPath=="/data")' >/dev/null
