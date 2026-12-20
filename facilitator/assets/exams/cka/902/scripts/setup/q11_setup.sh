#!/bin/bash
# Q11 CRDs + explain
mkdir -p /tmp/exam/q11 && chmod 777 /tmp/exam/q11
for i in 1 2 3 4 5; do
  kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.16.2/cert-manager.crds.yaml >/dev/null && break; sleep 5
done
echo "q11 setup done"
