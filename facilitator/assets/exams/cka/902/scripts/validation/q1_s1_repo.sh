#!/bin/bash
helm repo list -o json 2>/dev/null | jq -e 'any(.[]; .name=="argo" and (.url|test("argoproj.github.io/argo-helm")))' >/dev/null || { echo "helm repo 'argo' missing"; exit 1; }
