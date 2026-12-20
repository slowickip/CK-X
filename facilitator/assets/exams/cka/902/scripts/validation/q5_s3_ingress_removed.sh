#!/bin/bash
kubectl -n web get ingress web >/dev/null 2>&1 && { echo "Ingress web still exists"; exit 1; }
kubectl -n web get svc web-service >/dev/null 2>&1 && kubectl -n web get secret web-tls >/dev/null 2>&1
