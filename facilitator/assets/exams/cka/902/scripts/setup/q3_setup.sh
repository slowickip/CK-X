#!/bin/bash
# Q3 HPA
kubectl create namespace autoscale --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: apache-deployment
  namespace: autoscale
spec:
  replicas: 1
  selector:
    matchLabels: {app: apache}
  template:
    metadata:
      labels: {app: apache}
    spec:
      containers:
      - name: httpd
        image: httpd:latest
        resources:
          requests: {cpu: 100m, memory: 64Mi}
Y
echo "q3 setup done"
