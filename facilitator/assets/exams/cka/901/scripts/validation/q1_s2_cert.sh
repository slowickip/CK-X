#!/bin/bash
D=/tmp/exam/q1; [ -s $D/prod-west.crt ] || { echo "prod-west.crt missing"; exit 1; }
kubectl --kubeconfig $D/multi.kubeconfig config view --raw -o jsonpath='{.users[?(@.name=="ops-admin")].user.client-certificate-data}' | base64 -d > /tmp/.q1exp 2>/dev/null
diff -wB /tmp/.q1exp $D/prod-west.crt >/dev/null || { echo "certificate does not match user ops-admin"; exit 1; }
exit 0
