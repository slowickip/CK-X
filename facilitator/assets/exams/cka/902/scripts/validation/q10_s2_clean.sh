#!/bin/bash
ssh controlplane 'test -f /opt/burst/q10.broken' </dev/null || exit 1
[ "$(ssh controlplane 'sudo ls /etc/kubernetes/manifests | wc -l' </dev/null)" -eq 4 ] || { echo "extra files in /etc/kubernetes/manifests"; exit 1; }
kubectl -n kube-system get pod kube-apiserver-controlplane -o json | jq -e '.status.phase=="Running" and all(.status.containerStatuses[]; .ready)' >/dev/null
