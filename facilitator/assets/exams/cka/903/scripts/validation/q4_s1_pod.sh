#!/bin/bash
kubectl -n infra get pod infra-probe -o json 2>/dev/null | jq -e '.status.phase=="Running" and .spec.nodeName=="controlplane" and .spec.containers[0].image=="busybox:1.36"' >/dev/null
