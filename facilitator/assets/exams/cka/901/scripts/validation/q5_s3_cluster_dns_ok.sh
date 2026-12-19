#!/bin/bash
kubectl -n finance exec dns-probe -- nslookup kubernetes.default.svc.cluster.local 2>/dev/null | sed -n '/Name:/,$p' | grep -q Address || { echo "cluster DNS broken"; exit 1; }
exit 0
