#!/bin/bash
ssh controlplane 'test -f /opt/burst/q7.broken' </dev/null || exit 1
ssh controlplane 'sudo grep -Eq -- "--controllers=\*" /etc/kubernetes/manifests/kube-controller-manager.yaml' </dev/null || { echo "controllers flag still missing *"; exit 1; }
kubectl -n cp-check delete deploy probe --ignore-not-found >/dev/null 2>&1
kubectl -n cp-check create deploy probe --image=nginx:alpine >/dev/null 2>&1
OK=1; for i in $(seq 1 15); do kubectl -n cp-check get deploy probe -o jsonpath='{.status.readyReplicas}' 2>/dev/null | grep -qx 1 && { OK=0; break; }; sleep 3; done
kubectl -n cp-check delete deploy probe --wait=false >/dev/null 2>&1
[ $OK -eq 0 ] || { echo "new Deployments still get no Pods"; exit 1; }
