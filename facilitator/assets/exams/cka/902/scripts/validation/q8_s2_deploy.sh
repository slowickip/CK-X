#!/bin/bash
grep -Eq 'claimName: *"?mariadb"?' /tmp/exam/q8/mariadb-deploy.yaml || { echo "mariadb-deploy.yaml not updated"; exit 1; }
kubectl -n mariadb get deploy mariadb -o json 2>/dev/null | jq -e '.status.readyReplicas==1 and any(.spec.template.spec.volumes[]; .persistentVolumeClaim.claimName=="mariadb")' >/dev/null
