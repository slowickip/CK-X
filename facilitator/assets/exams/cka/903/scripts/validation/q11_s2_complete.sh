#!/bin/bash
kubectl -n batch get job report -o json 2>/dev/null | jq -e '.status.succeeded==1' >/dev/null || { echo "Job not complete"; exit 1; }
P=$(kubectl -n batch get pods -l job-name=report -o jsonpath='{.items[0].metadata.name}')
kubectl -n batch logs $P -c uploader 2>/dev/null | grep -q 'line 5'
