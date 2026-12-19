#!/bin/bash
IP=$(kubectl -n finance get svc billing -o jsonpath='{.spec.clusterIP}')
for i in 1 2 3; do
  kubectl -n finance exec dns-probe -- nslookup billing.corp.internal 2>/dev/null | sed -n '/Name:/,$p' | grep -q "$IP" && exit 0
  sleep 3
done
echo "billing.corp.internal does not resolve to $IP"; exit 1
