#!/bin/bash
D=/tmp/exam/q1
[ "$(kubectl --kubeconfig $D/multi.kubeconfig config current-context 2>/dev/null)" = "audit" ] || { echo "current-context in multi.kubeconfig is not audit"; exit 1; }
kubectl get nodes >/dev/null 2>&1 || { echo "default kubeconfig broken"; exit 1; }
exit 0
