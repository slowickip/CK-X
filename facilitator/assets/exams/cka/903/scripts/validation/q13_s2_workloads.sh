#!/bin/bash
ssh node01 'test -f /opt/burst/q13.broken' </dev/null || exit 1
kubectl -n kube-system get pods -o wide --field-selector spec.nodeName=node01 --no-headers | grep -E 'calico-node|kube-proxy' | grep -v Running && { echo "node01 system pods not running"; exit 1; }
[ "$(kubectl -n kube-system get pods --field-selector spec.nodeName=node01 --no-headers | grep -cE 'kube-proxy|calico-node')" -ge 2 ]
