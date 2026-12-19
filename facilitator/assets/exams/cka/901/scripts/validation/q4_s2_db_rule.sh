#!/bin/bash
kubectl -n pay get netpol checkout-egress -o json 2>/dev/null | jq -e '
 any(.spec.egress[];
   any(.to[]?; .podSelector.matchLabels.app=="db" and .namespaceSelector==null)
   and any(.ports[]?; (.port|tostring)=="5432" and ((.protocol // "TCP")=="TCP")))' >/dev/null
