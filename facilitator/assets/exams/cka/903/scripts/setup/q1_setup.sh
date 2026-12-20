#!/bin/bash
# Q1 requests/limits math
kubectl create namespace resources --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: wordpress
  namespace: resources
spec:
  replicas: 3
  selector:
    matchLabels: {app: wordpress}
  template:
    metadata:
      labels: {app: wordpress}
    spec:
      initContainers:
      - name: init-setup
        image: busybox:latest
        command: ["sh", "-c", "echo preparing; sleep 2"]
      containers:
      - name: wordpress
        image: nginx:alpine
Y
echo "q1 setup done"
