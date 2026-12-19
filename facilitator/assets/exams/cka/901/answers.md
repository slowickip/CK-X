# CKA Burst (1h) — Solutions

Target pace: ~5 min per task. If a task takes more than 7 minutes, flag it and move on.

## Q1 — kubeconfig contexts
```bash
K=/tmp/exam/q1/multi.kubeconfig
kubectl --kubeconfig $K config get-contexts -o name > /tmp/exam/q1/contexts.txt
kubectl --kubeconfig $K config view -o jsonpath='{.contexts[?(@.name=="prod-west")].context.user}'   # -> ops-admin
kubectl --kubeconfig $K config view --raw \
  -o jsonpath='{.users[?(@.name=="ops-admin")].user.client-certificate-data}' | base64 -d > /tmp/exam/q1/prod-west.crt
kubectl --kubeconfig $K config use-context audit
```
Traps: `--raw` is required (otherwise the data is `DATA+OMITTED`), and always pass `--kubeconfig` so your default config is not touched.

## Q2 — Kustomize overlay
`/tmp/exam/q2/overlays/prod/kustomization.yaml`:
```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: kz-prod
resources:
- ../../base
replicas:
- name: api
  count: 3
images:
- name: nginx
  newTag: 1.27-alpine
labels:
- pairs:
    env: prod
  includeTemplates: true
configMapGenerator:
- name: api-config
  behavior: merge
  literals:
  - MODE=production
```
```bash
kubectl kustomize /tmp/exam/q2/overlays/prod      # check first
kubectl apply -k /tmp/exam/q2/overlays/prod
kubectl -n kz-prod delete cm api-config-old
kubectl -n kz-prod rollout status deploy api
```
Traps: `behavior: merge` keeps `LOG_LEVEL`; without it Kustomize errors (name already exists). `labels.includeTemplates: true` (or `commonLabels`) puts the label on the Pod template. Don't forget the cleanup.

## Q3 — Gateway API HTTPRoute
```bash
kubectl label ns shop gateway-access=allowed     # the 'web' listener only allows namespaces with this label
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: shop-route
  namespace: shop
spec:
  parentRefs:
  - name: main-gw
    namespace: gw-infra
    sectionName: web
  hostnames:
  - shop.exam.local
  rules:
  - matches:
    - path: {type: PathPrefix, value: /api}
      headers:
      - name: x-canary
        value: "true"
    backendRefs:
    - {name: shop-v2, port: 8080}
  - matches:
    - path: {type: PathPrefix, value: /}
    backendRefs:
    - {name: shop-v1, port: 8080, weight: 80}
    - {name: shop-v2, port: 8080, weight: 20}
```
Traps: path and header in the **same** `matches` item means AND. Check `kubectl -n gw-infra get gateway main-gw -o yaml` for `allowedRoutes` before writing the route. Docs: search "HTTPRoute" on gateway-api.sigs.k8s.io.

## Q4 — NetworkPolicy egress
```bash
kubectl -n pay get netpol        # find legacy-open-egress
kubectl -n pay delete netpol legacy-open-egress
```
```yaml
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: checkout-egress
  namespace: pay
spec:
  podSelector:
    matchLabels: {app: checkout}
  policyTypes: [Egress]
  egress:
  - to:
    - podSelector:
        matchLabels: {app: db}
    ports:
    - {protocol: TCP, port: 5432}
  - to:
    - namespaceSelector:
        matchLabels: {kubernetes.io/metadata.name: ledger}
      podSelector:                 # same list item = AND
        matchLabels: {app: ledger-api}
    ports:
    - {protocol: TCP, port: 8443}
  - ports:
    - {protocol: UDP, port: 53}
    - {protocol: TCP, port: 53}
```
Traps: a `- podSelector` with its own dash would be OR (any ledger-api in any namespace). `policyTypes: [Egress]` only, so ingress is unaffected. Policies are additive, so the allow-all one had to go.

## Q5 — CoreDNS custom domain
```bash
kubectl -n kube-system get cm coredns -o yaml > /tmp/exam/q5/coredns-backup.yaml
kubectl -n kube-system edit cm coredns
```
Add inside the `.:53 {` block, above `kubernetes`:
```
rewrite name billing.corp.internal billing.finance.svc.cluster.local
```
```bash
kubectl -n kube-system rollout restart deploy coredns     # or wait ~30s for 'reload'
kubectl -n finance exec dns-probe -- nslookup billing.corp.internal
kubectl -n finance exec dns-probe -- nslookup kubernetes.default.svc.cluster.local
```
Trap: back up **before** editing.

## Q6 — PriorityClass + affinity
```yaml
apiVersion: scheduling.k8s.io/v1
kind: PriorityClass
metadata:
  name: critical-batch
value: 900000
preemptionPolicy: Never
globalDefault: false
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cruncher
  namespace: sched
spec:
  replicas: 2
  selector:
    matchLabels: {app: cruncher}
  template:
    metadata:
      labels: {app: cruncher, id: burst-7}
    spec:
      priorityClassName: critical-batch
      affinity:
        nodeAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            nodeSelectorTerms:
            - matchExpressions:
              - {key: tier, operator: In, values: [compute]}
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
          - labelSelector:
              matchLabels: {app: cruncher}
            topologyKey: kubernetes.io/hostname
      containers:
      - name: nginx
        image: nginx:1.27-alpine
```
With one worker, one Pod runs on `node01` and the second stays Pending. That is expected.

## Q7 — Pod dnsConfig
```yaml
apiVersion: v1
kind: Pod
metadata:
  name: resolver
  namespace: dnsq
spec:
  dnsPolicy: ClusterFirst
  dnsConfig:
    searches: [corp.internal]
    options:
    - name: ndots
      value: "2"
    - name: edns0
  containers:
  - name: resolver
    image: busybox:1.36
    command: ["sleep", "3600"]
```
```bash
kubectl -n dnsq exec resolver -- cat /etc/resolv.conf > /tmp/exam/q7/resolv.conf
```
Trap: `value: "2"` must be a string.

## Q8 — DaemonSet on every node
```yaml
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-agent
  namespace: ops
spec:
  selector:
    matchLabels: {app: node-agent}
  template:
    metadata:
      labels: {app: node-agent, component: logging}
    spec:
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
      - name: agent
        image: busybox:1.36
        command: ["sleep", "86400"]
        resources:
          requests: {cpu: 10m, memory: 16Mi}
```
Check with `kubectl describe node controlplane | grep -i taint`.

## Q9 — Broken Deployment + result.json
```bash
kubectl -n fixme describe deploy web; kubectl -n fixme get pods     # ImagePullBackOff + probe on 8080
kubectl -n fixme set image deploy/web web=nginx:1.27-alpine
kubectl -n fixme patch deploy web --type=json \
  -p='[{"op":"replace","path":"/spec/template/spec/containers/0/readinessProbe/httpGet/port","value":80}]'
kubectl -n fixme rollout status deploy web
echo '{"deployment": "web", "readyReplicas": 3, "image": "nginx:1.27-alpine"}' > /tmp/exam/q9/result.json
jq . /tmp/exam/q9/result.json
```
Traps: there are two faults. `3` is a number, not `"3"`.

## Q10 — etcd backup
```bash
ssh controlplane
sudo ETCDCTL_API=3 etcdctl --endpoints=https://127.0.0.1:2379 \
  --cacert=/etc/kubernetes/pki/etcd/ca.crt \
  --cert=/etc/kubernetes/pki/etcd/server.crt \
  --key=/etc/kubernetes/pki/etcd/server.key \
  snapshot save /opt/burst/etcd-backup.db
sudo etcdutl snapshot status /opt/burst/etcd-backup.db -w table
kubectl -n kube-system get pod etcd-controlplane -o jsonpath='{.spec.containers[0].image}'   # registry.k8s.io/etcd:3.x.y-0
echo 3.x.y | sudo tee /opt/burst/etcd-version.txt
```
Cert paths: `grep -E 'cert|key|trusted' /etc/kubernetes/manifests/etcd.yaml`.

## Q11 — kubeadm upgrade (control plane only)
```bash
ssh controlplane
sudo apt-get update
apt-cache madison kubeadm | head -3                    # pick the newest 1.38.x-*
sudo apt-mark unhold kubeadm
sudo apt-get install -y kubeadm='1.38.X-*'
sudo apt-mark hold kubeadm
sudo kubeadm upgrade plan
sudo kubeadm upgrade apply v1.38.X -y
kubectl drain controlplane --ignore-daemonsets          # from the jumphost works too
sudo apt-mark unhold kubelet kubectl
sudo apt-get install -y kubelet='1.38.X-*' kubectl='1.38.X-*'
sudo apt-mark hold kubelet kubectl
sudo systemctl daemon-reload && sudo systemctl restart kubelet
kubectl uncordon controlplane
kubectl get nodes
```
Traps: don't forget the uncordon, and don't touch `node01`. Docs: search "Upgrading kubeadm clusters".
