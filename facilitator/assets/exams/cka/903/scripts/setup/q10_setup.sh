#!/bin/bash
# Q10 logs + top to file
mkdir -p /tmp/exam/q10 && chmod 777 /tmp/exam/q10
kubectl create namespace monitor --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: v1
kind: Pod
metadata:
  name: log-gen
  namespace: monitor
spec:
  containers:
  - name: app
    image: busybox:latest
    command: ["sh", "-c", "i=0; while true; do i=$((i+1)); if [ $((i % 4)) -eq 0 ]; then echo \"ERROR payment timeout id=$i\"; else echo \"INFO request ok id=$i\"; fi; sleep 3; done"]
  - name: helper
    image: busybox:latest
    command: ["sh", "-c", "while true; do echo 'ERROR helper noise'; sleep 5; done"]
---
apiVersion: v1
kind: Pod
metadata:
  name: cpu-hog
  namespace: monitor
spec:
  containers:
  - name: burn
    image: busybox:latest
    command: ["sh", "-c", "while true; do :; done"]
    resources:
      limits: {cpu: 300m}
---
apiVersion: v1
kind: Pod
metadata:
  name: idle-1
  namespace: monitor
spec:
  containers:
  - name: idle
    image: busybox:latest
    command: ["sleep", "86400"]
Y
echo "q10 setup done"
