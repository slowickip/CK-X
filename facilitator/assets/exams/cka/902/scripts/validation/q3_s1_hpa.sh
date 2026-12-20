#!/bin/bash
kubectl -n autoscale get hpa.v2.autoscaling apache-server -o json 2>/dev/null | jq -e '
 .spec.scaleTargetRef.kind=="Deployment" and .spec.scaleTargetRef.name=="apache-deployment"
 and .spec.minReplicas==1 and .spec.maxReplicas==4
 and any(.spec.metrics[]; .type=="Resource" and .resource.name=="cpu" and .resource.target.type=="Utilization" and .resource.target.averageUtilization==50)' >/dev/null
