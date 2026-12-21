#!/bin/bash
ssh controlplane 'sudo test -d /var/lib/etcd-restored/member' </dev/null || { echo "snapshot never restored"; exit 1; }
kubectl -n etcd-check get cm restore-proof -o jsonpath='{.data.state}' 2>/dev/null | grep -qx before-snapshot || { echo "restore-proof not back: cluster not restored"; exit 1; }
