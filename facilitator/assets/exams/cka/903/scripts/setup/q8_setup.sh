#!/bin/bash
# Q8 node NotReady (candidate triggers it)
ssh node01 'sudo mkdir -p /opt/burst && sudo rm -f /opt/burst/q8.broken && sudo tee /opt/burst/break-node.sh >/dev/null && sudo chmod 755 /opt/burst/break-node.sh' </dev/null <<'S'
#!/bin/bash
# Breaks the kubelet on node01 on purpose for the exam task
F=$(ls /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf /etc/systemd/system/kubelet.service.d/10-kubeadm.conf 2>/dev/null | head -1)
sed -i 's#--kubeconfig=/etc/kubernetes/kubelet.conf#--kubeconfig=/etc/kubernetes/kubelet-node.conf#' "$F"
systemctl daemon-reload
systemctl stop kubelet
systemctl disable kubelet 2>/dev/null
touch /opt/burst/q8.broken
echo "kubelet on node01 is broken."
S
echo "q8 setup done"
