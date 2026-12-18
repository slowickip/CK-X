#!/bin/bash
# Syncs the Multipass cluster details mounted at /opt/ckx (from ./cluster/state on the Mac)
# into the jumphost: SSH key for the nodes, kubeconfig and /etc/hosts entries.
# Called on container start and at the beginning of every exam.
set -e
SRC=/opt/ckx
HOME_DIR=/home/candidate

if [ ! -f "$SRC/kubeconfig" ]; then
  echo "[ckx-sync] $SRC/kubeconfig missing - run ./ckx cluster up on the host" >&2
  exit 1
fi

# /etc/hosts: node names -> Multipass IPs (block is replaced on every sync)
if [ -f "$SRC/hosts" ]; then
  tmp=$(mktemp)
  sed '/# ckx-begin/,/# ckx-end/d' /etc/hosts >"$tmp"
  { echo '# ckx-begin'; cat "$SRC/hosts"; echo '# ckx-end'; } >>"$tmp"
  cat "$tmp" >/etc/hosts   # /etc/hosts is a bind mount: rewrite in place
  rm -f "$tmp"
fi

# SSH key + client config so `ssh controlplane` / `ssh node01` just work
mkdir -p "$HOME_DIR/.ssh"
install -m 600 "$SRC/ssh/id_ed25519" "$HOME_DIR/.ssh/id_ed25519"
install -m 644 "$SRC/ssh/id_ed25519.pub" "$HOME_DIR/.ssh/id_ed25519.pub"
{
  echo "Host *"
  echo "  User candidate"
  echo "  IdentityFile $HOME_DIR/.ssh/id_ed25519"
  echo "  StrictHostKeyChecking no"
  echo "  UserKnownHostsFile /dev/null"
  echo "  LogLevel ERROR"
} >"$HOME_DIR/.ssh/config"
chmod 700 "$HOME_DIR/.ssh"; chmod 600 "$HOME_DIR/.ssh/config"

# kubeconfig (server: https://controlplane:6443)
mkdir -p "$HOME_DIR/.kube"
install -m 600 "$SRC/kubeconfig" "$HOME_DIR/.kube/config"
install -m 600 "$SRC/kubeconfig" "$HOME_DIR/.kube/kubeconfig"

echo "[ckx-sync] cluster: $(awk '{printf "%s(%s) ", $2, $1}' "$SRC/hosts" 2>/dev/null)"
