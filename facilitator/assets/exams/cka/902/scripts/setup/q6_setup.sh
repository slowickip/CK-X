#!/bin/bash
# Q6 NodePort + containerPort
kubectl create namespace relative --dry-run=client -o yaml | kubectl apply -f -
kubectl -n relative create deployment nodeport-deployment --image=nginx:alpine --replicas=2 --dry-run=client -o yaml | kubectl apply -f -
echo "q6 setup done"
