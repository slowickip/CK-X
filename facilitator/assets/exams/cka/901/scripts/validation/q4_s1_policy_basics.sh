#!/bin/bash
kubectl -n pay get netpol legacy-open-egress >/dev/null 2>&1 && { echo "legacy-open-egress still exists"; exit 1; }
kubectl -n pay get netpol checkout-egress -o json 2>/dev/null | jq -e '
 .spec.podSelector.matchLabels=={"app":"checkout"} and .spec.policyTypes==["Egress"]' >/dev/null
