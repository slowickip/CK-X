#!/bin/bash
kubectl get sc low-latency -o json 2>/dev/null | jq -e '.provisioner=="rancher.io/local-path" and .volumeBindingMode=="WaitForFirstConsumer"
 and .metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true"' >/dev/null
