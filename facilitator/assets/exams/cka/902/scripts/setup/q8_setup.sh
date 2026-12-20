#!/bin/bash
# Q8 PVC bound to an existing PV
D=/tmp/exam/q8; mkdir -p $D
kubectl create namespace mariadb --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -f - <<'Y'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: mariadb-pv
spec:
  capacity: {storage: 250Mi}
  accessModes: [ReadWriteOnce]
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: /mnt/mariadb-data
    type: DirectoryOrCreate
Y
cat > $D/mariadb-deploy.yaml <<'Y'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: mariadb
  namespace: mariadb
spec:
  replicas: 1
  selector:
    matchLabels: {app: mariadb}
  template:
    metadata:
      labels: {app: mariadb}
    spec:
      containers:
      - name: mariadb
        image: busybox:latest
        command: ["sh", "-c", "date >> /var/lib/mysql/started.log; sleep 86400"]
        volumeMounts:
        - name: data
          mountPath: /var/lib/mysql
      volumes:
      - name: data
        persistentVolumeClaim:
          claimName: ""
Y
chmod -R 777 $D
echo "q8 setup done"
