#!/bin/bash
ssh controlplane 'test -f /opt/burst/q10.broken' </dev/null || { echo "break script was never run"; exit 1; }
ssh controlplane 'sudo grep -q -- "--etcd-servers=https://127.0.0.1:2379" /etc/kubernetes/manifests/kube-apiserver.yaml' </dev/null || { echo "etcd-servers still wrong"; exit 1; }
kubectl get --raw /readyz >/dev/null 2>&1 || { echo "apiserver not ready"; exit 1; }
