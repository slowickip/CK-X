#!/bin/bash
ssh node01 'curl -sk --max-time 5 --tlsv1.3 https://ckaquestion.k8s.local' </dev/null | grep -q 'nginx-static ok' || { echo "TLS 1.3 request failed"; exit 1; }
ssh node01 'curl -sk --max-time 5 --tls-max 1.2 https://ckaquestion.k8s.local' </dev/null >/dev/null 2>&1 && { echo "TLS 1.2 still accepted"; exit 1; }
exit 0
