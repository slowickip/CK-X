#!/bin/bash
F=/tmp/exam/q1/argo-helm.yaml; [ -s $F ] || exit 1
grep -q 'kind: CustomResourceDefinition' $F && { echo "CRDs still rendered"; exit 1; }
exit 0
