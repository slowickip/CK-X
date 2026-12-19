#!/bin/bash
IMG=$(kubectl -n kube-system get pods -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}')
VER=$(echo "${IMG##*:}" | sed 's/-.*//; s/^v//')
GOT=$(ssh controlplane 'sudo cat /opt/burst/etcd-version.txt' </dev/null 2>/dev/null | tr -d '[:space:]' | sed 's/^v//')
[ -n "$VER" ] && [ "$GOT" = "$VER" ] || { echo "etcd-version.txt '$GOT' != '$VER'"; exit 1; }
exit 0
