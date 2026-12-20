#!/bin/bash
kubectl -n orders get endpointslices -l kubernetes.io/service-name=orders -o json | jq -e '[.items[].endpoints[]?|select(.conditions.ready)]|length==2' >/dev/null || { echo "service has no ready endpoints"; exit 1; }
kubectl -n orders exec client -- wget -qO- -T 5 http://orders:8080 2>/dev/null | grep -qi 'welcome to nginx'
