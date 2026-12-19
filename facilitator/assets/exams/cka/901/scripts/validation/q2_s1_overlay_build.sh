#!/bin/bash
OUT=$(kubectl kustomize /tmp/exam/q2/overlays/prod 2>/dev/null) || { echo "overlay does not build"; exit 1; }
echo "$OUT" | grep -q 'image: nginx:1.27-alpine' || exit 1
echo "$OUT" | grep -q 'replicas: 3' || exit 1
echo "$OUT" | grep -q 'MODE: production' || exit 1
echo "$OUT" | grep -q 'LOG_LEVEL: info' || exit 1
echo "$OUT" | grep -q 'env: prod' || exit 1
grep -q 'replicas: 1' /tmp/exam/q2/base/deployment.yaml && grep -q 'nginx:1.25-alpine' /tmp/exam/q2/base/deployment.yaml || { echo "base was modified"; exit 1; }
exit 0
