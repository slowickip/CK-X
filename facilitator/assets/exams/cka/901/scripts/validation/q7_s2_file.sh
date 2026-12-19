#!/bin/bash
F=/tmp/exam/q7/resolv.conf; [ -s $F ] || { echo "resolv.conf not saved"; exit 1; }
grep -q '^nameserver' $F && grep -q 'corp.internal' $F && grep -q 'ndots:2' $F && grep -q 'svc.cluster.local' $F
