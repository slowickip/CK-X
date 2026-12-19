#!/bin/bash
# Q5 CoreDNS custom domain
mkdir -p /tmp/exam/q5 && chmod 777 /tmp/exam/q5
kubectl create namespace finance --dry-run=client -o yaml | kubectl apply -f -
kubectl -n finance create deployment billing --image=nginx:alpine --dry-run=client -o yaml | kubectl apply -f -
kubectl -n finance expose deployment billing --port=80 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n finance run dns-probe --image=busybox:latest --dry-run=client -o yaml --command -- sleep 86400 | kubectl apply -f -
echo "q5 setup done"
