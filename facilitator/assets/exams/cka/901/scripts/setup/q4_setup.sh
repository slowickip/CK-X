#!/bin/bash
# Q4 NetworkPolicy egress
kubectl create namespace pay --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace ledger --dry-run=client -o yaml | kubectl apply -f -
kubectl create namespace sandbox --dry-run=client -o yaml | kubectl apply -f -
kubectl label namespace ledger team=ledger --overwrite
kubectl -n pay run checkout --image=nginx:alpine --labels=app=checkout --dry-run=client -o yaml | kubectl apply -f -
kubectl -n pay run db --image=nginx:alpine --labels=app=db --dry-run=client -o yaml | kubectl apply -f -
kubectl -n ledger run ledger-api --image=nginx:alpine --labels=app=ledger-api --dry-run=client -o yaml | kubectl apply -f -
kubectl -n sandbox run ledger-api --image=nginx:alpine --labels=app=ledger-api --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: legacy-open-egress
  namespace: pay
spec:
  podSelector: {}
  policyTypes:
  - Egress
  egress:
  - {}
Y
echo "q4 setup done"
