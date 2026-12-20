#!/bin/bash
N=$(kubectl get sc -o json | jq '[.items[]|select(.metadata.annotations["storageclass.kubernetes.io/is-default-class"]=="true")]|length')
[ "$N" -eq 1 ] || { echo "$N default StorageClasses"; exit 1; }
