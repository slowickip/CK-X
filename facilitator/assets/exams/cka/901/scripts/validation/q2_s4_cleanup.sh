#!/bin/bash
kubectl -n kz-prod get cm api-config-old >/dev/null 2>&1 && { echo "api-config-old still exists"; exit 1; }
kubectl get ns kz-prod >/dev/null 2>&1 || exit 1
exit 0
