#!/bin/bash
C=$(kubectl -n nginx-static get cm nginx-config -o jsonpath='{.data.nginx\.conf}')
echo "$C" | grep -Eq '^\s*ssl_protocols\s+TLSv1\.3;' || { echo "ssl_protocols not TLSv1.3 only"; exit 1; }
kubectl -n nginx-static get deploy nginx-static -o json | jq -e '.status.readyReplicas==1 and .status.updatedReplicas==1 and .status.replicas==1' >/dev/null
