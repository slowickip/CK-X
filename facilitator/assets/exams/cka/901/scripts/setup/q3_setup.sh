#!/bin/bash
# Q3 Gateway API
if ! kubectl get crd httproutes.gateway.networking.k8s.io >/dev/null 2>&1; then
  for i in 1 2 3 4 5; do
    kubectl apply -f https://github.com/kubernetes-sigs/gateway-api/releases/download/v1.2.1/standard-install.yaml && break
    sleep 5
  done
fi
kubectl wait --for=condition=Established crd/gatewayclasses.gateway.networking.k8s.io crd/gateways.gateway.networking.k8s.io crd/httproutes.gateway.networking.k8s.io --timeout=90s
kubectl create namespace gw-infra --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace shop --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: gateway.networking.k8s.io/v1
kind: GatewayClass
metadata:
  name: exam-gc
spec:
  controllerName: exam.local/gateway-controller
---
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: main-gw
  namespace: gw-infra
spec:
  gatewayClassName: exam-gc
  listeners:
  - name: web
    port: 80
    protocol: HTTP
    allowedRoutes:
      namespaces:
        from: Selector
        selector:
          matchLabels:
            gateway-access: allowed
  - name: admin
    port: 8080
    protocol: HTTP
    allowedRoutes:
      namespaces:
        from: Same
Y
for v in v1 v2; do
  kubectl -n shop create deployment shop-$v --image=nginx:alpine --dry-run=client -o yaml | kubectl apply -f -
  kubectl -n shop expose deployment shop-$v --port=8080 --target-port=80 --dry-run=client -o yaml | kubectl apply -f -
done
echo "q3 setup done"
