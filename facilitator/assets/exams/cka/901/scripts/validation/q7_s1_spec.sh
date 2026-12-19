#!/bin/bash
kubectl -n dnsq get pod resolver -o json 2>/dev/null | jq -e '
 .status.phase=="Running" and .spec.containers[0].image=="busybox:1.36"
 and ((.spec.dnsPolicy // "ClusterFirst")=="ClusterFirst")
 and (.spec.dnsConfig.searches|index("corp.internal")!=null)
 and any(.spec.dnsConfig.options[]; .name=="ndots" and .value=="2")
 and any(.spec.dnsConfig.options[]; .name=="edns0")' >/dev/null
