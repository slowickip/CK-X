#!/bin/bash
D=/tmp/exam/q12/overlays/staging
OUT=$(kubectl kustomize $D 2>/dev/null) || { echo "overlay does not build"; exit 1; }
echo "$OUT" | grep -q 'name: stg-cache' && echo "$OUT" | grep -q 'namespace: staging' && echo "$OUT" | grep -q 'memory: 128Mi' && echo "$OUT" | grep -q 'replicas: 2' || exit 1
grep -q 'image: redis:alpine' /tmp/exam/q12/base/deployment.yaml && ! grep -q 128Mi /tmp/exam/q12/base/deployment.yaml || { echo "base was modified"; exit 1; }
