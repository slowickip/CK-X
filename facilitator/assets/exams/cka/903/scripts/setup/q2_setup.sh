#!/bin/bash
# Q2 Ingress + NodePort
kubectl create namespace echo-sound --dry-run=client -o yaml | kubectl apply -f -
kubectl -n echo-sound create deployment echo --image=nginx:alpine --dry-run=client -o yaml | kubectl apply -f -
echo "q2 setup done"
