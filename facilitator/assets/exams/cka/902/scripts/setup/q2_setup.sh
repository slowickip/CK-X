#!/bin/bash
# Q2 classic sidecar
kubectl create namespace blog --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: wordpress
  namespace: blog
spec:
  replicas: 1
  selector:
    matchLabels: {app: wordpress}
  template:
    metadata:
      labels: {app: wordpress}
    spec:
      containers:
      - name: wordpress
        image: busybox:latest
        command: ["/bin/sh", "-c", "while true; do echo \"$(date) wordpress request served\" >> /var/log/wordpress.log; sleep 2; done"]
Y
echo "q2 setup done"
