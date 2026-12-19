#!/bin/bash
kubectl -n pay get netpol checkout-egress -o json 2>/dev/null | jq -e '
 any(.spec.egress[];
   any(.to[]?; .podSelector.matchLabels.app=="ledger-api"
        and (.namespaceSelector.matchLabels["kubernetes.io/metadata.name"]=="ledger" or .namespaceSelector.matchLabels.team=="ledger"))
   and any(.ports[]?; (.port|tostring)=="8443" and ((.protocol // "TCP")=="TCP")))
 and (all(.spec.egress[].to[]?; (.podSelector.matchLabels.app!="ledger-api") or (.namespaceSelector!=null)))' >/dev/null
