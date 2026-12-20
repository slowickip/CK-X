#!/bin/bash
kubectl -n web get gateway web-gateway -o json 2>/dev/null | jq -e '.spec.gatewayClassName=="nginx-class" and
 any(.spec.listeners[]; .protocol=="HTTPS" and .port==443 and .hostname=="gateway.web.k8s.local"
   and ((.tls.mode // "Terminate")=="Terminate") and any(.tls.certificateRefs[]?; .name=="web-tls"))' >/dev/null
