#!/bin/bash
# Q7 pick the least permissive NetworkPolicy
D=/tmp/exam/q7; mkdir -p $D
kubectl create namespace frontend --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace backend --dry-run=client -o yaml | kubectl apply -f -
kubectl -n frontend run frontend --image=nginx:alpine --labels=app=frontend --dry-run=client -o yaml | kubectl apply -f -
kubectl -n backend run backend --image=nginx:alpine --labels=app=backend --dry-run=client -o yaml | kubectl apply -f -
cat > $D/netpol-1.yaml <<'Y'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-allow-a
  namespace: backend
spec:
  podSelector:
    matchLabels: {app: backend}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: frontend}
    - podSelector:
        matchLabels: {app: frontend}
    ports:
    - {protocol: TCP, port: 8080}
Y
cat > $D/netpol-2.yaml <<'Y'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-allow-b
  namespace: backend
spec:
  podSelector:
    matchLabels: {app: backend}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: frontend}
Y
cat > $D/netpol-3.yaml <<'Y'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-allow-c
  namespace: backend
spec:
  podSelector:
    matchLabels: {app: backend}
  policyTypes: [Ingress]
  ingress:
  - from:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: frontend}
      podSelector:
        matchLabels: {app: frontend}
    ports:
    - {protocol: TCP, port: 8080}
Y
chmod -R 755 $D
echo "q7 setup done"
