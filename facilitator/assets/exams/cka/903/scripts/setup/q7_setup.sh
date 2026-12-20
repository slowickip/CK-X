#!/bin/bash
# Q7 control-plane multi-fault (candidate triggers it)
ssh controlplane 'sudo mkdir -p /opt/burst && sudo rm -f /opt/burst/q7.broken && sudo tee /opt/burst/break-control-plane.sh >/dev/null && sudo chmod 755 /opt/burst/break-control-plane.sh' </dev/null <<'S'
#!/bin/bash
# Breaks two control-plane components on purpose for the exam task
M=/etc/kubernetes/manifests
sed -i 's#--kubeconfig=/etc/kubernetes/scheduler.conf#--kubeconfig=/etc/kubernetes/scheduler-config.conf#' $M/kube-scheduler.yaml
sed -i 's#--controllers=\*,bootstrapsigner,tokencleaner#--controllers=bootstrapsigner,tokencleaner#' $M/kube-controller-manager.yaml
touch /opt/burst/q7.broken
echo "Control plane broken. New Deployments will not get Pods until you fix it."
S
kubectl create namespace cp-check --dry-run=client -o yaml | kubectl apply -f -
echo "q7 setup done"
