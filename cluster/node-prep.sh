#!/bin/bash
# Prepares an Ubuntu VM as a kubeadm node: containerd, kubeadm/kubelet/kubectl, kernel settings.
# Runs as root inside each Multipass VM (pushed and executed by ./ckx).
# Usage: node-prep.sh <k8s-minor e.g. 1.37> "<space separated images to pre-pull>"
set -euo pipefail

K8S_MINOR="$1"
PREPULL="${2:-}"
export DEBIAN_FRONTEND=noninteractive

log() { echo "[$(hostname)] $*"; }

cloud-init status --wait >/dev/null 2>&1 || true

log "Disabling swap"
swapoff -a
sed -i '/\sswap\s/ s/^#*/#/' /etc/fstab

log "Kernel modules and sysctl"
cat >/etc/modules-load.d/k8s.conf <<EOF
overlay
br_netfilter
EOF
modprobe overlay
modprobe br_netfilter
cat >/etc/sysctl.d/99-kubernetes.conf <<EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system >/dev/null

log "Installing Kubernetes v${K8S_MINOR} packages"
apt-get install -y -qq containerd apt-transport-https ca-certificates curl gpg jq >/dev/null
mkdir -p /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/Release.key" \
  | gpg --dearmor --yes -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v${K8S_MINOR}/deb/ /" \
  >/etc/apt/sources.list.d/kubernetes.list
apt-get update -qq
apt-get install -y -qq kubelet kubeadm kubectl cri-tools >/dev/null
apt-mark hold kubelet kubeadm kubectl >/dev/null

log "Configuring containerd (systemd cgroups, matching pause image)"
mkdir -p /etc/containerd
containerd config default >/etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
PAUSE_IMAGE="$(kubeadm config images list 2>/dev/null | grep '/pause:' | head -1 || true)"
if [ -n "$PAUSE_IMAGE" ]; then
  sed -i "s#sandbox_image = \".*\"#sandbox_image = \"${PAUSE_IMAGE}\"#; s#sandbox = '.*'#sandbox = '${PAUSE_IMAGE}'#" /etc/containerd/config.toml
fi
systemctl restart containerd
systemctl enable --now kubelet >/dev/null 2>&1

cat >/etc/crictl.yaml <<EOF
runtime-endpoint: unix:///run/containerd/containerd.sock
image-endpoint: unix:///run/containerd/containerd.sock
timeout: 10
EOF

log "Pre-pulling control plane and lab images"
kubeadm config images pull >/dev/null
for img in $PREPULL; do
  crictl pull "$img" >/dev/null 2>&1 || log "warning: could not pre-pull $img"
done

log "Shell niceties"
for home in /root /home/candidate; do
  grep -q 'alias k=kubectl' "$home/.bashrc" 2>/dev/null || cat >>"$home/.bashrc" <<'EOF'
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k
export ETCDCTL_API=3
EOF
done

touch /etc/ckx-prepped
log "Node prep complete"
