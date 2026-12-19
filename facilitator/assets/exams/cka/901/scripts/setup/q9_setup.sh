#!/bin/bash
# Q9 broken deployment + result.json
mkdir -p /tmp/exam/q9 && chmod 777 /tmp/exam/q9
kubectl create namespace fixme --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  namespace: fixme
  labels:
    app: web
    tier: frontend
spec:
  replicas: 3
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
        tier: frontend
    spec:
      containers:
      - name: web
        image: nginx:1.27-alpinee
        ports:
        - containerPort: 80
        readinessProbe:
          httpGet:
            path: /
            port: 8080
          periodSeconds: 3
Y
echo "q9 setup done"
