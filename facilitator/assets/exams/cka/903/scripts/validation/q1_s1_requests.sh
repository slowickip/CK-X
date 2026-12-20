#!/bin/bash
kubectl -n resources get deploy wordpress -o json 2>/dev/null | jq -e '.spec.template.spec as $s |
 ($s.initContainers[0].resources.requests.cpu!=null) and ($s.initContainers[0].resources.requests.memory!=null)
 and $s.initContainers[0].resources.requests==$s.containers[0].resources.requests' >/dev/null || { echo "init and main requests missing or different"; exit 1; }
