#!/bin/bash
# Q4 PriorityClass = highest user-defined - 1
kubectl apply -f - <<'Y'
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: batch-low}
value: 1000
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: team-gold}
value: 742000
---
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata: {name: team-silver}
value: 500000
Y
kubectl create namespace priority --dry-run=client -o yaml | kubectl apply -f -
for d in busybox-logger other-app; do
kubectl apply -f - <<Y
apiVersion: apps/v1
kind: Deployment
metadata:
  name: $d
  namespace: priority
spec:
  replicas: 1
  selector:
    matchLabels: {app: $d}
  template:
    metadata:
      labels: {app: $d}
    spec:
      containers:
      - name: main
        image: busybox:latest
        command: ["sh", "-c", "while true; do echo running; sleep 10; done"]
Y
done
echo "q4 setup done"
