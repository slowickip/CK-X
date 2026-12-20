#!/bin/bash
# Q6 Service troubleshooting
kubectl create namespace orders --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders-api
  namespace: orders
spec:
  replicas: 2
  selector:
    matchLabels: {app: orders-api}
  template:
    metadata:
      labels: {app: orders-api, tier: backend}
    spec:
      containers:
      - name: api
        image: nginx:alpine
        ports:
        - name: http
          containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: orders
  namespace: orders
spec:
  selector: {app: orders}
  ports:
  - port: 8080
    targetPort: web
---
apiVersion: v1
kind: Pod
metadata:
  name: client
  namespace: orders
spec:
  containers:
  - name: client
    image: busybox:latest
    command: ["sleep", "86400"]
Y
echo "q6 setup done"
