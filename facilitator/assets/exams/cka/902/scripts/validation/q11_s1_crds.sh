#!/bin/bash
F=/tmp/exam/q11/resources.txt; [ -s $F ] || { echo "resources.txt missing"; exit 1; }
for c in certificaterequests certificates challenges clusterissuers issuers orders; do grep -q "^$c\.\(cert-manager\|acme.cert-manager\)\.io" $F || { echo "missing $c"; exit 1; }; done
grep -q 'gateway.networking.k8s.io\|projectcalico' $F && { echo "contains non cert-manager CRDs"; exit 1; }
exit 0
