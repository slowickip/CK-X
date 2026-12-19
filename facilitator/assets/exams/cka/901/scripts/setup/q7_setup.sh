#!/bin/bash
# Q7 pod dnsConfig
mkdir -p /tmp/exam/q7 && chmod 777 /tmp/exam/q7
kubectl create namespace dnsq --dry-run=client -o yaml | kubectl apply -f -
echo "q7 setup done"
