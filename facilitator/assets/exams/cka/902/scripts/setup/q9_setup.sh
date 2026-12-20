#!/bin/bash
# Q9 StorageClass default switch + dynamic PVC
kubectl create namespace storage --dry-run=client -o yaml | kubectl apply -f -
echo "q9 setup done"
# ---- runs last (glob order): snapshot for Q13 etcd restore ----
kubectl create namespace etcd-check --dry-run=client -o yaml | kubectl apply -f -
kubectl -n etcd-check create configmap restore-proof --from-literal=state=before-snapshot --dry-run=client -o yaml | kubectl apply -f -
sleep 2
ssh controlplane "sudo mkdir -p /opt/burst && sudo rm -rf /var/lib/etcd-restored && sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /opt/burst/etcd-snapshot.db" </dev/null | cat
kubectl -n etcd-check delete configmap restore-proof
echo "q13 snapshot taken"
