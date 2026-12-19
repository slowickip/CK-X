#!/bin/bash
MINOR=$(kubectl version -o json 2>/dev/null | jq -r '.serverVersion.minor' | tr -dc '0-9')
[ "$MINOR" = "38" ] || { echo "API server is not 1.38"; exit 1; }
for c in kube-controller-manager kube-scheduler; do
  kubectl -n kube-system get pod $c-controlplane -o jsonpath='{.spec.containers[0].image}' | grep -q ':v1\.38\.' || { echo "$c not 1.38"; exit 1; }
done
exit 0
