#!/bin/bash
F=/tmp/exam/q1/argo-helm.yaml; [ -s $F ] || { echo "argo-helm.yaml missing"; exit 1; }
grep -q 'helm.sh/chart: argo-cd-7.7.3' $F || { echo "not chart argo-cd 7.7.3"; exit 1; }
grep -q 'namespace: argocd' $F || { echo "namespace argocd not used"; exit 1; }
grep -q 'name: argocd-server' $F || { echo "release name must be argocd"; exit 1; }
