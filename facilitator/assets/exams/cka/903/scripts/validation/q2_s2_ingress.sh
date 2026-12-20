#!/bin/bash
kubectl -n echo-sound get ingress echo -o json 2>/dev/null | jq -e 'any(.spec.rules[]; .host=="example.org" and
 any(.http.paths[]; .path=="/echo" and .pathType=="Prefix" and .backend.service.name=="echo-service" and .backend.service.port.number==8080))' >/dev/null
