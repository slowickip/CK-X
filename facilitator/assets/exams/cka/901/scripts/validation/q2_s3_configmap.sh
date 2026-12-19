#!/bin/bash
CM=$(kubectl -n kz-prod get deploy api -o jsonpath='{.spec.template.spec.containers[0].envFrom[0].configMapRef.name}' 2>/dev/null)
[[ "$CM" == api-config-* ]] || { echo "deployment not using generated api-config-<hash>"; exit 1; }
kubectl -n kz-prod get cm "$CM" -o json | jq -e '.data.MODE=="production" and .data.LOG_LEVEL=="info"' >/dev/null
