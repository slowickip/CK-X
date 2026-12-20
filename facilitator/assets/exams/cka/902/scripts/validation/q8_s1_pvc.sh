#!/bin/bash
kubectl -n mariadb get pvc mariadb -o json 2>/dev/null | jq -e '.status.phase=="Bound" and .spec.volumeName=="mariadb-pv"
 and .spec.accessModes==["ReadWriteOnce"] and .spec.resources.requests.storage=="250Mi"' >/dev/null
