#!/bin/bash
# Q1 kubeconfig contexts
D=/tmp/exam/q1; mkdir -p $D
mkcert() { printf -- "-----BEGIN CERTIFICATE-----\n%s\n-----END CERTIFICATE-----\n" "$(head -c 700 /dev/urandom | base64 -w 64)" | base64 -w0; }
mkkey()  { printf -- "-----BEGIN PRIVATE KEY-----\n%s\n-----END PRIVATE KEY-----\n" "$(head -c 300 /dev/urandom | base64 -w 64)" | base64 -w0; }
cat > $D/multi.kubeconfig <<KC
apiVersion: v1
kind: Config
clusters:
- name: east-cluster
  cluster:
    server: https://10.20.0.10:6443
    insecure-skip-tls-verify: true
- name: west-cluster
  cluster:
    server: https://10.30.0.10:6443
    insecure-skip-tls-verify: true
users:
- name: dev-user
  user:
    client-certificate-data: $(mkcert)
    client-key-data: $(mkkey)
- name: ops-admin
  user:
    client-certificate-data: $(mkcert)
    client-key-data: $(mkkey)
- name: audit-ro
  user:
    client-certificate-data: $(mkcert)
    client-key-data: $(mkkey)
contexts:
- name: dev-east
  context: {cluster: east-cluster, user: dev-user, namespace: dev}
- name: prod-west
  context: {cluster: west-cluster, user: ops-admin, namespace: prod}
- name: audit
  context: {cluster: west-cluster, user: audit-ro}
- name: staging-east
  context: {cluster: east-cluster, user: dev-user, namespace: staging}
current-context: dev-east
KC
chmod -R 777 $D
echo "q1 setup done"
