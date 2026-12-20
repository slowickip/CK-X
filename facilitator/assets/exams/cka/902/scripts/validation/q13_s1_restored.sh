#!/bin/bash
kubectl -n etcd-check get cm restore-proof -o jsonpath='{.data.state}' 2>/dev/null | grep -qx before-snapshot || { echo "restore-proof not back: cluster not restored"; exit 1; }
