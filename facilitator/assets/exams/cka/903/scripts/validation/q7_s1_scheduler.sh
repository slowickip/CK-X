#!/bin/bash
ssh controlplane 'test -f /opt/burst/q7.broken' </dev/null || { echo "break script was never run"; exit 1; }
kubectl -n kube-system get pod kube-scheduler-controlplane -o json | jq -e '.status.phase=="Running" and all(.status.containerStatuses[]; .ready)' >/dev/null || { echo "scheduler not healthy"; exit 1; }
ssh controlplane 'sudo grep -q -- "--kubeconfig=/etc/kubernetes/scheduler.conf" /etc/kubernetes/manifests/kube-scheduler.yaml' </dev/null
