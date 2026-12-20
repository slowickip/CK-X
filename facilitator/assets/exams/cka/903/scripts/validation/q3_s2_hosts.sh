#!/bin/bash
IP=$(kubectl -n nginx-static get svc nginx-static -o jsonpath='{.spec.clusterIP}')
ssh node01 "grep -Eq '^$IP\s+.*ckaquestion\.k8s\.local' /etc/hosts" </dev/null || { echo "/etc/hosts on node01 missing '$IP ckaquestion.k8s.local'"; exit 1; }
