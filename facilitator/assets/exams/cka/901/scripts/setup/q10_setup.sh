#!/bin/bash
# Q10 etcd backup
ssh controlplane "sudo mkdir -p /opt/burst && sudo rm -f /opt/burst/etcd-backup.db /opt/burst/etcd-version.txt && sudo touch /opt/burst/.start" </dev/null
echo "q10 setup done"
