#!/bin/bash
F=/tmp/exam/q5/coredns-backup.yaml; [ -s $F ] || { echo "backup missing"; exit 1; }
grep -q 'kind: ConfigMap' $F && grep -q 'name: coredns' $F && grep -q 'Corefile' $F || { echo "backup is not the coredns ConfigMap"; exit 1; }
grep -q 'corp.internal' $F && { echo "backup was taken after the change"; exit 1; }
exit 0
