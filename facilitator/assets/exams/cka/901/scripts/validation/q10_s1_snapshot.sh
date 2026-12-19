#!/bin/bash
ssh controlplane 'sudo test -s /opt/burst/etcd-backup.db && sudo test /opt/burst/etcd-backup.db -nt /opt/burst/.start && sudo etcdutl snapshot status /opt/burst/etcd-backup.db' </dev/null >/dev/null 2>&1 \
  || { echo "no valid snapshot at /opt/burst/etcd-backup.db"; exit 1; }
exit 0
