#!/bin/bash
kubectl get node controlplane -o jsonpath='{.status.nodeInfo.kubeletVersion}' | grep -q '^v1\.38\.' || { echo "controlplane kubelet not 1.38"; exit 1; }
ssh controlplane 'kubectl version --client -o json' </dev/null 2>/dev/null | jq -e '.clientVersion.minor|test("^38")' >/dev/null || { echo "kubectl on controlplane not 1.38"; exit 1; }
exit 0
