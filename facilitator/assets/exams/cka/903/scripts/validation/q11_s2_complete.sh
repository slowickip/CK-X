#!/bin/bash
kubectl -n batch get job report -o json 2>/dev/null | jq -e '.status.succeeded==1' >/dev/null || { echo "Job not complete"; exit 1; }
P=$(kubectl -n batch get pods -l job-name=report -o jsonpath='{.items[0].metadata.name}')
OUT=$(kubectl -n batch logs $P -c uploader 2>&1)
echo "$OUT" | grep -q 'line 5' && exit 0
# Q13 (kubeadm reset of node01) deletes finished containers and their logs; then the completed Job is the evidence
echo "$OUT" | grep -q 'unable to retrieve container logs' && ssh node01 'test -f /opt/burst/q13.broken' </dev/null && exit 0
echo "sidecar did not see the output"; exit 1
