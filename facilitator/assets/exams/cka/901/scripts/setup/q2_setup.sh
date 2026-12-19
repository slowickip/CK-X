#!/bin/bash
# Q2 kustomize
D=/tmp/exam/q2; mkdir -p $D/base $D/overlays/prod
cat > $D/base/deployment.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
  labels:
    app: api
spec:
  replicas: 1
  selector:
    matchLabels:
      app: api
  template:
    metadata:
      labels:
        app: api
    spec:
      containers:
      - name: api
        image: nginx:1.25-alpine
        ports:
        - containerPort: 80
        envFrom:
        - configMapRef:
            name: api-config
Y
cat > $D/base/service.yaml <<'Y'
apiVersion: v1
kind: Service
metadata:
  name: api
spec:
  selector:
    app: api
  ports:
  - port: 80
    targetPort: 80
Y
cat > $D/base/kustomization.yaml <<'Y'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- deployment.yaml
- service.yaml
configMapGenerator:
- name: api-config
  literals:
  - MODE=dev
  - LOG_LEVEL=info
Y
cat > $D/overlays/prod/kustomization.yaml <<'Y'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: kz-prod
resources:
- ../../base
Y
chmod -R 777 $D
kubectl create namespace kz-prod --dry-run=client -o yaml | kubectl apply -f -
kubectl -n kz-prod create configmap api-config-old --from-literal=MODE=legacy --dry-run=client -o yaml | kubectl apply -f -
echo "q2 setup done"
