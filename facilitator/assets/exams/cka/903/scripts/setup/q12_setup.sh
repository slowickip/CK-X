#!/bin/bash
# Q12 Kustomize patches/namePrefix
D=/tmp/exam/q12; mkdir -p $D/base $D/overlays/staging
cat > $D/base/deployment.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cache
spec:
  replicas: 1
  selector:
    matchLabels: {app: cache}
  template:
    metadata:
      labels: {app: cache}
    spec:
      containers:
      - name: cache
        image: redis:alpine
        ports:
        - containerPort: 6379
Y
cat > $D/base/service.yaml <<'Y'
apiVersion: v1
kind: Service
metadata:
  name: cache
spec:
  selector: {app: cache}
  ports:
  - port: 6379
Y
cat > $D/base/kustomization.yaml <<'Y'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
Y
chmod -R 777 $D
kubectl create namespace staging --dry-run=client -o yaml | kubectl apply -f -
echo "q12 setup done"
