#!/bin/bash
# Q9 rollout history / undo / scale
mkdir -p /tmp/exam/q9 && chmod 777 /tmp/exam/q9
kubectl create namespace ops-b --dry-run=client -o yaml | kubectl apply -f -
kubectl -n ops-b create deployment api-gw --image=nginx:1.25-alpine --replicas=2 --dry-run=client -o yaml | kubectl apply -f -
kubectl -n ops-b annotate deploy api-gw kubernetes.io/change-cause="initial release 1.25" --overwrite
sleep 3
kubectl -n ops-b set image deploy/api-gw nginx=nginx:1.26-alpine
kubectl -n ops-b annotate deploy api-gw kubernetes.io/change-cause="upgrade to 1.26" --overwrite
sleep 3
kubectl -n ops-b set image deploy/api-gw nginx=nginx:1.26-alpine-hotfx
kubectl -n ops-b annotate deploy api-gw kubernetes.io/change-cause="hotfix" --overwrite
echo "q9 setup done"
