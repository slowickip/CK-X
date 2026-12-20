#!/bin/bash
# Q5 migrate Ingress to Gateway API (HTTPS)
if ! kubectl get crd httproutes.gateway.networking.k8s.io >/dev/null 2>&1; then
  for i in 1 2 3 4 5; do kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.1/standard-install.yaml && break; sleep 5; done
fi
kubectl wait --for=condition=Established crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=90s
kubectl create namespace web --dry-run=client -o yaml | kubectl apply -f -
H=gateway.web.k8s.local
D=$(mktemp -d)
if command -v openssl >/dev/null 2>&1; then
  openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=$H" -keyout $D/k -out $D/c >/dev/null 2>&1
else
  ssh controlplane "openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj /CN=$H -keyout /tmp/q5k -out /tmp/q5c >/dev/null 2>&1; cat /tmp/q5c" </dev/null > $D/c
  ssh controlplane "cat /tmp/q5k; rm -f /tmp/q5k /tmp/q5c" </dev/null > $D/k
fi
kubectl -n web create secret tls web-tls --cert=$D/c --key=$D/k --dry-run=client -o yaml | kubectl apply -f -
rm -rf $D
kubectl -n web create deployment web --image=nginx:alpine --dry-run=client -o yaml | kubectl apply -f -
kubectl -n web expose deployment web --name=web-service --port=80 --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<Y
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: nginx-class
spec:
  controllerName: exam.local/nginx-gateway
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: web
  namespace: web
spec:
  tls:
  - hosts: [$H]
    secretName: web-tls
  rules:
  - host: $H
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: web-service
            port:
              number: 80
Y
echo "q5 setup done"
