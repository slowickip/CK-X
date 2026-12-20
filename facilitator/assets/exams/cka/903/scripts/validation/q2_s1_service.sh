#!/bin/bash
kubectl -n echo-sound get svc echo-service -o json 2>/dev/null | jq -e '.spec.type=="NodePort" and .spec.selector.app=="echo"
 and any(.spec.ports[]; .port==8080 and ((.targetPort|tostring)=="80"))' >/dev/null || exit 1
P=$(kubectl -n echo-sound get svc echo-service -o jsonpath='{.spec.ports[0].nodePort}')
curl -s --max-time 5 http://node01:$P | grep -qi 'welcome to nginx'
