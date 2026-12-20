#!/bin/bash
# Q11 native sidecar in a Job
kubectl create namespace batch --dry-run=client -o yaml | kubectl apply -f -
echo "q11 setup done"
