#!/bin/bash
kubectl -n relative get svc nodeport-service -o json 2>/dev/null | jq -e '.spec.type=="NodePort"
 and .spec.selector.app=="nodeport-deployment"
 and any(.spec.ports[]; .port==80 and .nodePort==30080 and ((.protocol//"TCP")=="TCP"))' >/dev/null
