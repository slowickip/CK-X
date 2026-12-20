# CKA Sprint B (75 min) — Solutions

Pace: ~5.5 min per task. Q13 (kubeadm join) goes LAST.

## Q1 — Requests math
```bash
kubectl -n resources scale deploy wordpress --replicas 0
kubectl describe node node01 | grep -A8 Allocatable; kubectl describe node node01 | grep -A10 'Allocated resources'
# free = allocatable - already requested; per pod = free * 0.9 / 3, rounded down
kubectl -n resources edit deploy wordpress   # same block on initContainers[0] and containers[0]
#   resources: {requests: {cpu: 450m, memory: 1000Mi}}
kubectl -n resources scale deploy wordpress --replicas 3
```
Pending Pods mean you overshot. The init container request counts too, which is why both get the same values.

## Q2 — Ingress + NodePort
```bash
kubectl -n echo-sound expose deploy echo --name echo-service --type NodePort --port 8080 --target-port 80
```
```yaml
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata: {name: echo, namespace: echo-sound}
spec:
  rules:
  - host: example.org
    http:
      paths:
      - path: /echo
        pathType: Prefix
        backend: {service: {name: echo-service, port: {number: 8080}}}
```

## Q3 — TLS 1.3 only
```bash
kubectl -n nginx-static edit cm nginx-config        # ssl_protocols TLSv1.3;
kubectl -n nginx-static rollout restart deploy nginx-static     # subPath mounts never update live
kubectl -n nginx-static get svc nginx-static        # ClusterIP
ssh node01 "echo '<ClusterIP> ckaquestion.k8s.local' | sudo tee -a /etc/hosts"
ssh node01 'curl -vk --tls-max 1.2 https://ckaquestion.k8s.local; curl -vk --tlsv1.3 https://ckaquestion.k8s.local'
```

## Q4 — Tolerations + placement
```bash
kubectl describe node controlplane | grep -A3 Taints     # control-plane + dedicated=infra
```
```yaml
apiVersion: v1
kind: Pod
metadata: {name: infra-probe, namespace: infra}
spec:
  nodeSelector: {kubernetes.io/hostname: controlplane}     # or nodeName: controlplane
  tolerations:
  - {key: node-role.kubernetes.io/control-plane, operator: Exists, effect: NoSchedule}
  - {key: dedicated, operator: Equal, value: infra, effect: NoSchedule}
  containers:
  - {name: probe, image: busybox:1.36, command: ["sleep", "3600"]}
```
A toleration only allows a node, it doesn't attract the Pod there. That's why you need both.

## Q5 — sysctl on node01
```bash
ssh node01
sudo tee /etc/sysctl.d/99-cka.conf <<'X'
net.ipv4.ip_forward = 1
net.bridge.bridge-nf-call-iptables = 1
net.ipv6.conf.all.forwarding = 1
net.netfilter.nf_conntrack_max = 131072
X
sudo sysctl --system
```

## Q6 — Service troubleshooting
```bash
kubectl -n orders get ep orders                           # empty
kubectl -n orders get pods --show-labels                  # app=orders-api; container port named http
kubectl -n orders patch svc orders -p '{"spec":{"selector":{"app":"orders-api"},"ports":[{"port":8080,"targetPort":"http"}]}}'
kubectl -n orders exec client -- wget -qO- orders:8080
```
Two faults: the selector, and a named targetPort that doesn't exist.

## Q7 — Control plane multi-fault
```bash
ssh controlplane && sudo /opt/burst/break-control-plane.sh
kubectl -n kube-system get pods            # scheduler CrashLoop
sudo crictl ps -a; sudo crictl logs <scheduler-id>   # scheduler-config.conf: no such file
sudo sed -i 's#scheduler-config.conf#scheduler.conf#' /etc/kubernetes/manifests/kube-scheduler.yaml
sudo grep controllers /etc/kubernetes/manifests/kube-controller-manager.yaml
sudo sed -i 's#--controllers=bootstrapsigner#--controllers=*,bootstrapsigner#' /etc/kubernetes/manifests/kube-controller-manager.yaml
kubectl create deploy t --image=nginx:alpine && kubectl get rs,pods -l app=t; kubectl delete deploy t
```
A Deployment with no ReplicaSet means the controller-manager is at fault. Pods stuck Pending with no events mean the scheduler is.

## Q8 — Node NotReady
```bash
ssh node01 && sudo /opt/burst/break-node.sh
sudo systemctl status kubelet; sudo journalctl -u kubelet -n 30
systemctl cat kubelet                       # drop-in: --kubeconfig=/etc/kubernetes/kubelet-node.conf (wrong)
sudo sed -i 's#kubelet-node.conf#kubelet.conf#' /usr/lib/systemd/system/kubelet.service.d/10-kubeadm.conf
sudo systemctl daemon-reload && sudo systemctl enable --now kubelet
```

## Q9 — Rollback
```bash
kubectl -n ops-b rollout history deploy api-gw          # rev 2 = 1.26
kubectl -n ops-b rollout undo deploy api-gw --to-revision=2
kubectl -n ops-b scale deploy api-gw --replicas 4
kubectl -n ops-b get deploy api-gw -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}' > /tmp/exam/q9/revision.txt
```
Trap: after an undo, the restored template gets a **new** revision number (4), not 2.

## Q10 — logs + top
```bash
kubectl -n monitor logs log-gen -c app | grep ERROR > /tmp/exam/q10/errors.log
kubectl -n monitor top pods --sort-by=cpu
echo cpu-hog > /tmp/exam/q10/top-pod.txt
```

## Q11 — Native sidecar Job
```yaml
apiVersion: batch/v1
kind: Job
metadata: {name: report, namespace: batch}
spec:
  template:
    spec:
      restartPolicy: Never
      initContainers:
      - name: uploader
        image: busybox:1.36
        restartPolicy: Always
        command: ["sh", "-c", "tail -F /shared/out.txt"]
        volumeMounts: [{name: shared, mountPath: /shared}]
      containers:
      - name: report
        image: busybox:1.36
        command: ["sh", "-c", "for i in 1 2 3 4 5; do echo \"line $i\" >> /shared/out.txt; sleep 1; done"]
        volumeMounts: [{name: shared, mountPath: /shared}]
      volumes:
      - {name: shared, emptyDir: {}}
```
A classic sidecar under `containers` never exits, so the Job would hang at 0/1.

## Q12 — Kustomize overlay with a patch
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: staging
namePrefix: stg-
resources:
- ../../base
replicas:
- {name: cache, count: 2}
patches:
- target: {kind: Deployment, name: cache}
  patch: |-
    apiVersion: apps/v1
    kind: Deployment
    metadata: {name: cache}
    spec:
      template:
        spec:
          containers:
          - name: cache
            resources: {limits: {memory: 128Mi}}
```
`kubectl apply -k /tmp/exam/q12/overlays/staging`

## Q13 — kubeadm join (last)
```bash
ssh node01 'sudo /opt/burst/remove-node.sh'
ssh controlplane 'sudo kubeadm token create --print-join-command'
ssh node01 'sudo kubeadm join controlplane:6443 --token ... --discovery-token-ca-cert-hash sha256:...'
kubectl get nodes -w
```
