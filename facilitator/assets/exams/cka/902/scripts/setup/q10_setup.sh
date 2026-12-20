#!/bin/bash
# Q10 kube-apiserver static pod fault (candidate triggers it)
ssh controlplane 'sudo mkdir -p /opt/burst && sudo rm -f /opt/burst/q10.broken && sudo tee /opt/burst/break-apiserver.sh >/dev/null && sudo chmod 755 /opt/burst/break-apiserver.sh' </dev/null <<'S'
#!/bin/bash
# Breaks the kube-apiserver on purpose for the exam task
M=/etc/kubernetes/manifests/kube-apiserver.yaml
sed -i 's#--etcd-servers=https://127.0.0.1:2379#--etcd-servers=https://127.0.0.1:2380#' $M
touch /opt/burst/q10.broken
echo "kube-apiserver is now broken. Fix it."
S
echo "q10 setup done"
