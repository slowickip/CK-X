#!/bin/bash
# 3 x request must use 60-100% of what node01 has left for this Deployment
cpu() { jq -r 'def c: if .==null then 0 elif test("m$") then (.[:-1]|tonumber) else (tonumber*1000) end; c'; }
mem() { jq -r 'def m: if .==null then 0 elif test("Ki$") then (.[:-2]|tonumber/1024) elif test("Mi$") then (.[:-2]|tonumber) elif test("Gi$") then (.[:-2]|tonumber*1024) elif test("k$") then (.[:-1]|tonumber/1048.576) elif test("M$") then (.[:-1]|tonumber/1.048576) elif test("G$") then (.[:-1]|tonumber*953.674) else (tonumber/1048576) end; m'; }
NODE=$(kubectl -n resources get pods -l app=wordpress -o jsonpath='{.items[0].spec.nodeName}')
[ -n "$NODE" ] || NODE=node01
AC=$(kubectl get node $NODE -o json | jq '.status.allocatable.cpu' | cpu)
AM=$(kubectl get node $NODE -o json | jq '.status.allocatable.memory' | mem)
read OC OM < <(kubectl get pods -A --field-selector spec.nodeName=$NODE,status.phase!=Succeeded,status.phase!=Failed -o json | jq -r '
 def c: if .==null then 0 elif test("m$") then (.[:-1]|tonumber) else (tonumber*1000) end;
 def m: if .==null then 0 elif test("Ki$") then (.[:-2]|tonumber/1024) elif test("Mi$") then (.[:-2]|tonumber) elif test("Gi$") then (.[:-2]|tonumber*1024) elif test("M$") then (.[:-1]|tonumber/1.048576) elif test("G$") then (.[:-1]|tonumber*953.674) else (tonumber/1048576) end;
 [.items[]|select(.metadata.namespace!="resources")|[.spec.containers[].resources.requests.cpu|c]|add] as $c |
 [.items[]|select(.metadata.namespace!="resources")|[.spec.containers[].resources.requests.memory|m]|add] as $m |
 "\($c|add) \($m|add)"')
RC=$(kubectl -n resources get deploy wordpress -o json | jq '.spec.template.spec.containers[0].resources.requests.cpu' | cpu)
RM=$(kubectl -n resources get deploy wordpress -o json | jq '.spec.template.spec.containers[0].resources.requests.memory' | mem)
jq -en --argjson ac "$AC" --argjson am "$AM" --argjson oc "$OC" --argjson om "$OM" --argjson rc "$RC" --argjson rm "$RM" '
 ($ac-$oc) as $fc | ($am-$om) as $fm |
 (3*$rc >= 0.6*$fc) and (3*$rc <= $fc) and (3*$rm >= 0.6*$fm) and (3*$rm <= $fm)' >/dev/null \
 || { echo "requests not sized to ~1/3 of free node resources (cpu req ${RC}m, free $((${AC%.*}-${OC%.*}))m)"; exit 1; }
