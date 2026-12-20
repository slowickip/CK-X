#!/bin/bash
# Q3 nginx TLSv1.3 only
H=ckaquestion.k8s.local
kubectl create namespace nginx-static --dry-run=client -o yaml | kubectl apply -f -
D=$(mktemp -d)
if command -v openssl >/dev/null 2>&1; then
  openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj "/CN=$H" -keyout $D/k -out $D/c >/dev/null 2>&1
else
  ssh controlplane "openssl req -x509 -nodes -newkey rsa:2048 -days 365 -subj /CN=$H -keyout /tmp/q3k -out /tmp/q3c >/dev/null 2>&1; cat /tmp/q3c" </dev/null > $D/c
  ssh controlplane "cat /tmp/q3k; rm -f /tmp/q3k /tmp/q3c" </dev/null > $D/k
fi
kubectl -n nginx-static create secret tls nginx-tls --cert=$D/c --key=$D/k --dry-run=client -o yaml | kubectl apply -f -
rm -rf $D
kubectl apply -f - <<'Y'
apiVersion: v1
kind: ConfigMap
metadata:
  name: nginx-config
  namespace: nginx-static
data:
  nginx.conf: |
    events {}
    http {
      server {
        listen 443 ssl;
        server_name ckaquestion.k8s.local;
        ssl_certificate /etc/nginx/tls/tls.crt;
        ssl_certificate_key /etc/nginx/tls/tls.key;
        ssl_protocols TLSv1.2 TLSv1.3;
        location / {
          return 200 "nginx-static ok\n";
        }
      }
    }
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: nginx-static
  namespace: nginx-static
spec:
  replicas: 1
  selector:
    matchLabels: {app: nginx-static}
  template:
    metadata:
      labels: {app: nginx-static}
    spec:
      containers:
      - name: nginx
        image: nginx:alpine
        ports:
        - containerPort: 443
        volumeMounts:
        - name: config
          mountPath: /etc/nginx/nginx.conf
          subPath: nginx.conf
        - name: tls
          mountPath: /etc/nginx/tls
      volumes:
      - name: config
        configMap: {name: nginx-config}
      - name: tls
        secret: {secretName: nginx-tls}
---
apiVersion: v1
kind: Service
metadata:
  name: nginx-static
  namespace: nginx-static
spec:
  selector: {app: nginx-static}
  ports:
  - port: 443
    targetPort: 443
Y
ssh node01 "sudo sed -i '/ckaquestion.k8s.local/d' /etc/hosts" </dev/null
echo "q3 setup done"
