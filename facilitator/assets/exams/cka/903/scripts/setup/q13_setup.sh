#!/bin/bash
# Q13 rejoin node01 (candidate triggers it)
ssh node01 'sudo mkdir -p /opt/burst && sudo rm -f /opt/burst/q13.broken && sudo tee /opt/burst/remove-node.sh >/dev/null && sudo chmod 755 /opt/burst/remove-node.sh' </dev/null <<'S'
#!/bin/bash
# Removes node01 from the cluster on purpose for the exam task
kubeadm reset -f >/dev/null 2>&1
rm -rf /etc/cni/net.d/* /etc/kubernetes/kubelet.conf
touch /opt/burst/q13.broken
echo "node01 was reset. Join it back to the cluster."
S
echo "q13 setup done"
