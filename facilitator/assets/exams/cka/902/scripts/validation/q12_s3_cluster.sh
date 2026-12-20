#!/bin/bash
A=system:serviceaccount:cicd:deploy-bot
[ "$(kubectl auth can-i list nodes --as=$A)" = yes ] || { echo "cannot list nodes"; exit 1; }
[ "$(kubectl auth can-i delete nodes --as=$A)" = no ] || exit 1
kubectl get clusterrole node-viewer >/dev/null 2>&1 && kubectl get clusterrolebinding deploy-bot-node-viewer >/dev/null 2>&1
