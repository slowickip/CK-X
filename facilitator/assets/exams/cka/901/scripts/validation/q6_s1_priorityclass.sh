#!/bin/bash
kubectl get priorityclass critical-batch -o json 2>/dev/null | jq -e '
 .value==900000 and .preemptionPolicy=="Never" and ((.globalDefault // false)==false)' >/dev/null
