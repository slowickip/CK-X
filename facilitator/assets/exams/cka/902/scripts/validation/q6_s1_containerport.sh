#!/bin/bash
kubectl -n relative get deploy nodeport-deployment -o json 2>/dev/null | jq -e '
 any(.spec.template.spec.containers[0].ports[]?; .name=="http" and .containerPort==80 and ((.protocol//"TCP")=="TCP"))
 and .status.readyReplicas==2 and .status.updatedReplicas==2' >/dev/null
