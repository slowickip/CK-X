# CKA Sprint A (75 min) — Solutions

Pace: ~5.5 min per task. Flag and skip anything over 7 minutes. Q13 (etcd restore) goes LAST.

## Q1 — Helm template without CRDs
```bash
helm repo add argo https://argoproj.github.io/argo-helm && helm repo update
helm show values argo/argo-cd --version 7.7.3 | grep -A3 '^crds:'      # crds.install
helm template argocd argo/argo-cd --version 7.7.3 -n argocd --set crds.install=false > /tmp/exam/q1/argo-helm.yaml
grep -c 'kind: CustomResourceDefinition' /tmp/exam/q1/argo-helm.yaml   # 0
```
Trap: `--skip-crds` doesn't help here, because Argo CD renders its CRDs as templates.

## Q2 — Classic sidecar
```bash
kubectl -n blog edit deploy wordpress
```
```yaml
    spec:
      containers:
      - name: wordpress
        ...
        volumeMounts: [{name: logs, mountPath: /var/log}]
      - name: sidecar
        image: busybox:stable
        command: ["/bin/sh", "-c", "tail -f /var/log/wordpress.log"]
        volumeMounts: [{name: logs, mountPath: /var/log}]
      volumes:
      - name: logs
        emptyDir: {}
```
`kubectl -n blog logs deploy/wordpress -c sidecar`

A native sidecar (the same container under `initContainers` with `restartPolicy: Always`) is accepted too. It starts before `wordpress`, so `tail -f` can fail once on the missing file and restart; `tail -F` avoids that.

## Q3 — HPA
```yaml
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata: {name: apache-server, namespace: autoscale}
spec:
  scaleTargetRef: {apiVersion: apps/v1, kind: Deployment, name: apache-deployment}
  minReplicas: 1
  maxReplicas: 4
  metrics:
  - type: Resource
    resource: {name: cpu, target: {type: Utilization, averageUtilization: 50}}
  behavior:
    scaleDown: {stabilizationWindowSeconds: 30}
```
Quick start: `kubectl autoscale deploy apache-deployment -n autoscale --name apache-server --cpu-percent=50 --min=1 --max=4 --dry-run=client -o yaml`, then add `behavior`.

## Q4 — PriorityClass
```bash
kubectl get pc --sort-by=.value          # ignore system-*; highest user one is team-gold 742000
kubectl create priorityclass high-priority --value=741999
kubectl -n priority patch deploy busybox-logger -p '{"spec":{"template":{"spec":{"priorityClassName":"high-priority"}}}}'
```

## Q5 — Ingress → Gateway API
```bash
kubectl -n web get ingress web -o yaml      # host gateway.web.k8s.local, secret web-tls, web-service:80
```
```yaml
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata: {name: web-gateway, namespace: web}
spec:
  gatewayClassName: nginx-class
  listeners:
  - name: https
    protocol: HTTPS
    port: 443
    hostname: gateway.web.k8s.local
    tls:
      mode: Terminate
      certificateRefs:
      - {kind: Secret, name: web-tls}
---
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata: {name: web-route, namespace: web}
spec:
  parentRefs: [{name: web-gateway}]
  hostnames: [gateway.web.k8s.local]
  rules:
  - matches: [{path: {type: PathPrefix, value: /}}]
    backendRefs: [{name: web-service, port: 80}]
```
`kubectl -n web delete ingress web`

## Q6 — NodePort + containerPort
```bash
kubectl -n relative edit deploy nodeport-deployment
#   ports: [{name: http, containerPort: 80, protocol: TCP}]
kubectl -n relative expose deploy nodeport-deployment --name nodeport-service --type NodePort --port 80 --dry-run=client -o yaml > svc.yaml
# add nodePort: 30080 under ports, then
kubectl apply -f svc.yaml && curl http://node01:30080
```

## Q7 — Least permissive NetworkPolicy
- `netpol-1`: namespaceSelector and podSelector are separate items, so it means OR. Too wide.
- `netpol-2`: the whole frontend namespace, all ports. Too wide.
- **`netpol-3`**: namespace AND pod in one item, port 8080. Correct.
```bash
kubectl apply -f /tmp/exam/q7/netpol-3.yaml
```

## Q8 — PVC bound to an existing PV
```yaml
apiVersion: v1
kind: PersistentVolumeClaim
metadata: {name: mariadb, namespace: mariadb}
spec:
  storageClassName: ""        # otherwise the default StorageClass grabs it and provisions a new volume
  volumeName: mariadb-pv      # optional, pins it
  accessModes: [ReadWriteOnce]
  resources: {requests: {storage: 250Mi}}
```
Set `claimName: mariadb` in `/tmp/exam/q8/mariadb-deploy.yaml`, then `kubectl apply -f /tmp/exam/q8/mariadb-deploy.yaml`.

## Q9 — StorageClass default + dynamic PVC
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: low-latency
  annotations: {storageclass.kubernetes.io/is-default-class: "true"}
provisioner: rancher.io/local-path
volumeBindingMode: WaitForFirstConsumer
```
```bash
kubectl patch sc local-path -p '{"metadata":{"annotations":{"storageclass.kubernetes.io/is-default-class":"false"}}}'
kubectl get sc      # exactly one (default)
```
PVC `cache-pvc` (no storageClassName, RWO, 100Mi) plus Pod `cache-pod` mounting it at `/data`. With WaitForFirstConsumer the PVC binds only once the Pod exists.

## Q10 — kube-apiserver fix
```bash
ssh controlplane
sudo /opt/burst/break-apiserver.sh
sudo crictl ps -a | grep apiserver; sudo crictl logs <id> 2>&1 | tail     # "connection refused ... 2380"
sudo grep etcd-servers /etc/kubernetes/manifests/kube-apiserver.yaml
sudo sed -i 's#127.0.0.1:2380#127.0.0.1:2379#' /etc/kubernetes/manifests/kube-apiserver.yaml
watch sudo crictl ps          # wait for the apiserver to come back, then kubectl get nodes
```
Ports: client 2379, peer 2380.

## Q11 — CRDs + explain
```bash
kubectl get crd | grep cert-manager > /tmp/exam/q11/resources.txt
kubectl explain certificate.spec.subject > /tmp/exam/q11/subject.txt
```

## Q12 — RBAC
```bash
kubectl -n cicd create sa deploy-bot
kubectl -n cicd create role deployer --verb=create,get,list,update --resource=deployments
kubectl -n cicd create rolebinding deployer-binding --role=deployer --serviceaccount=cicd:deploy-bot
kubectl create clusterrole node-viewer --verb=get,list --resource=nodes
kubectl create clusterrolebinding deploy-bot-node-viewer --clusterrole=node-viewer --serviceaccount=cicd:deploy-bot
kubectl auth can-i delete deployments -n cicd --as=system:serviceaccount:cicd:deploy-bot   # no
```

## Q13 — etcd restore (last)
```bash
ssh controlplane
sudo etcdutl snapshot restore /opt/burst/etcd-snapshot.db --data-dir /var/lib/etcd-restored
sudo vi /etc/kubernetes/manifests/etcd.yaml
#   volumes: - hostPath: {path: /var/lib/etcd-restored, ...}  name: etcd-data
watch sudo crictl ps       # etcd and kube-apiserver restart (1-2 min)
kubectl -n etcd-check get cm restore-proof
```
Trap: change the **hostPath** volume (the mountPath and `--data-dir` can stay `/var/lib/etcd`). If you change `--data-dir` too, change the mountPath to match.
