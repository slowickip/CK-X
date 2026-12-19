#!/bin/bash
kubectl -n pay get netpol checkout-egress -o json 2>/dev/null | jq -e '
 any(.spec.egress[].ports[]?; (.port|tostring)=="53" and .protocol=="UDP")
 and any(.spec.egress[].ports[]?; (.port|tostring)=="53" and ((.protocol // "TCP")=="TCP"))' >/dev/null
