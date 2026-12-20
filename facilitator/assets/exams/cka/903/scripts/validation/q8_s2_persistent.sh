#!/bin/bash
ssh node01 'test -f /opt/burst/q8.broken && systemctl is-enabled kubelet && systemctl is-active kubelet' </dev/null >/dev/null || { echo "kubelet not enabled/active"; exit 1; }
ssh node01 'grep -rq -- "--kubeconfig=/etc/kubernetes/kubelet.conf" /usr/lib/systemd/system/kubelet.service.d/ /etc/systemd/system/kubelet.service.d/ 2>/dev/null' </dev/null || { echo "kubelet drop-in still wrong"; exit 1; }
