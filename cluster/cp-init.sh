#!/bin/bash
# Initialises the control plane with kubeadm and installs the cluster add-ons.
# Runs as root on the control plane VM (pushed and executed by ./ckx).
# Usage: cp-init.sh <cp-name> <cp-ip> <pod-cidr> <svc-cidr> <calico-version> <local-path-version> <metrics-server:true|false>
set -euo pipefail

CP_NAME="$1"; CP_IP="$2"; POD_CIDR="$3"; SVC_CIDR="$4"
CALICO_VERSION="$5"; LOCAL_PATH_VERSION="$6"; METRICS_SERVER="$7"

log() { echo "[$(hostname)] $*"; }
export KUBECONFIG=/etc/kubernetes/admin.conf

if [ ! -f /etc/kubernetes/admin.conf ]; then
  log "kubeadm init (advertise ${CP_IP})"
  cat >/root/kubeadm-config.yaml <<EOF
apiVersion: kubeadm.k8s.io/v1beta4
kind: InitConfiguration
localAPIEndpoint:
  advertiseAddress: ${CP_IP}
  bindPort: 6443
nodeRegistration:
  name: ${CP_NAME}
  criSocket: unix:///run/containerd/containerd.sock
---
apiVersion: kubeadm.k8s.io/v1beta4
kind: ClusterConfiguration
clusterName: kubernetes
controlPlaneEndpoint: ${CP_NAME}:6443
apiServer:
  certSANs:
    - ${CP_NAME}
    - ${CP_IP}
    - localhost
    - 127.0.0.1
networking:
  podSubnet: ${POD_CIDR}
  serviceSubnet: ${SVC_CIDR}
---
apiVersion: kubelet.config.k8s.io/v1beta1
kind: KubeletConfiguration
cgroupDriver: systemd
EOF
  kubeadm init --config /root/kubeadm-config.yaml --upload-certs
fi

log "kubeconfig for root and candidate"
mkdir -p /root/.kube /home/candidate/.kube
cp /etc/kubernetes/admin.conf /root/.kube/config
cp /etc/kubernetes/admin.conf /home/candidate/.kube/config
chown -R candidate:candidate /home/candidate/.kube

log "Installing Calico ${CALICO_VERSION} (pod CIDR ${POD_CIDR})"
curl -fsSL "https://raw.githubusercontent.com/projectcalico/calico/${CALICO_VERSION}/manifests/calico.yaml" -o /root/calico.yaml
# Set the IP pool explicitly to the kubeadm pod CIDR
python3 - "$POD_CIDR" <<'PY'
import re, sys
cidr = sys.argv[1]
p = '/root/calico.yaml'
s = open(p).read()
s = re.sub(r'# - name: CALICO_IPV4POOL_CIDR\n(\s*)#   value: "[^"]*"',
           lambda m: f'- name: CALICO_IPV4POOL_CIDR\n{m.group(1)}  value: "{cidr}"', s)
open(p, 'w').write(s)
PY
kubectl apply -f /root/calico.yaml >/dev/null

log "Installing etcdctl/etcdutl matching the cluster's etcd"
ETCD_TAG="$(kubeadm config images list 2>/dev/null | grep '/etcd:' | sed 's/.*etcd://; s/-.*//')"
ARCH="$(dpkg --print-architecture)"
if [ -n "$ETCD_TAG" ] && ! command -v etcdctl >/dev/null; then
  curl -fsSL "https://github.com/etcd-io/etcd/releases/download/v${ETCD_TAG}/etcd-v${ETCD_TAG}-linux-${ARCH}.tar.gz" -o /tmp/etcd.tgz \
    && tar -xzf /tmp/etcd.tgz -C /tmp \
    && install -m 0755 "/tmp/etcd-v${ETCD_TAG}-linux-${ARCH}/etcdctl" "/tmp/etcd-v${ETCD_TAG}-linux-${ARCH}/etcdutl" /usr/local/bin/ \
    || log "warning: could not install etcdctl ${ETCD_TAG}"
  rm -rf /tmp/etcd.tgz /tmp/etcd-v*
fi

log "Installing local-path-provisioner ${LOCAL_PATH_VERSION} (StorageClass local-path, default)"
kubectl apply -f "https://raw.githubusercontent.com/rancher/local-path-provisioner/${LOCAL_PATH_VERSION}/deploy/local-path-storage.yaml" >/dev/null
kubectl annotate storageclass local-path storageclass.kubernetes.io/is-default-class=true --overwrite >/dev/null

if [ "$METRICS_SERVER" = "true" ]; then
  log "Installing metrics-server"
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml >/dev/null
  # kubeadm kubelet serving certs are self-signed
  kubectl -n kube-system get deployment metrics-server -o jsonpath='{.spec.template.spec.containers[0].args}' | grep -q kubelet-insecure-tls \
    || kubectl -n kube-system patch deployment metrics-server --type=json \
    -p='[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
fi

log "Control plane ready"
