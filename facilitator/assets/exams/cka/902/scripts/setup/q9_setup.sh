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
# A snapshot from setup time would roll back every object the candidate creates in Q1-Q12.
# Refresh it every 30s (same restore-proof dance) until the candidate starts the restore,
# so restoring it only loses the last few seconds of work.
ssh controlplane 'sudo tee /usr/local/sbin/ckx-q13-snapshot >/dev/null && sudo chmod 755 /usr/local/sbin/ckx-q13-snapshot' </dev/null <<'S'
#!/bin/bash
[ -e /var/lib/etcd-restored ] && exit 0
grep -q etcd-restored /etc/kubernetes/manifests/etcd.yaml && exit 0
export KUBECONFIG=/etc/kubernetes/admin.conf
K="kubectl --request-timeout=5s -n etcd-check"
$K create configmap restore-proof --from-literal=state=before-snapshot --dry-run=client -o yaml | $K apply -f - >/dev/null 2>&1 || exit 0
sleep 1
ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 --cacert=/etc/kubernetes/pki/etcd/ca.crt --cert=/etc/kubernetes/pki/etcd/server.crt --key=/etc/kubernetes/pki/etcd/server.key snapshot save /opt/burst/.snap.tmp >/dev/null 2>&1 \
  && chmod 600 /opt/burst/.snap.tmp && mv -f /opt/burst/.snap.tmp /opt/burst/etcd-snapshot.db
for i in 1 2 3 4 5; do $K delete configmap restore-proof --ignore-not-found >/dev/null 2>&1 && break; sleep 2; done
S
ssh controlplane 'sudo tee /etc/systemd/system/ckx-q13-snapshot.service >/dev/null' </dev/null <<'S'
[Unit]
Description=CK-X Q13 snapshot refresh
[Service]
Type=oneshot
ExecStart=/usr/local/sbin/ckx-q13-snapshot
S
ssh controlplane 'sudo tee /etc/systemd/system/ckx-q13-snapshot.timer >/dev/null' </dev/null <<'S'
[Unit]
Description=CK-X Q13 snapshot refresh
[Timer]
OnActiveSec=30
OnUnitActiveSec=30
AccuracySec=1s
[Install]
WantedBy=timers.target
S
ssh controlplane 'sudo systemctl daemon-reload && sudo systemctl enable --now ckx-q13-snapshot.timer' </dev/null
echo "q13 snapshot taken"
