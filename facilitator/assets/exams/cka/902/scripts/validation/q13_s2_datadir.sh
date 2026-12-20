#!/bin/bash
ssh controlplane 'sudo test -d /var/lib/etcd-restored/member' </dev/null || { echo "/var/lib/etcd-restored not created"; exit 1; }
ssh controlplane 'sudo grep -Eq "path: /var/lib/etcd-restored/?$" /etc/kubernetes/manifests/etcd.yaml' </dev/null || { echo "etcd hostPath not pointing to /var/lib/etcd-restored"; exit 1; }
kubectl get nodes >/dev/null 2>&1
