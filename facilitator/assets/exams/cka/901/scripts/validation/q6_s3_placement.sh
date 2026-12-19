#!/bin/bash
# Expected Running pods = min(2, schedulable tier=compute nodes); the rest must stay Pending
N=$(kubectl get nodes -l tier=compute -o json | jq '[.items[]|select((.spec.unschedulable//false)==false)]|length')
EXP=$(( N < 2 ? N : 2 ))
RUN=$(kubectl -n sched get pods -l app=cruncher --field-selector=status.phase=Running -o jsonpath='{range .items[*]}{.spec.nodeName}{"\n"}{end}')
[ "$(echo "$RUN" | grep -c .)" -eq "$EXP" ] || { echo "expected $EXP running pods"; exit 1; }
[ "$(echo "$RUN" | grep . | sort -u | wc -l)" -eq "$EXP" ] || { echo "pods share a node"; exit 1; }
for n in $RUN; do [ "$(kubectl get node $n -o jsonpath='{.metadata.labels.tier}')" = "compute" ] || exit 1; done
PEND=$(kubectl -n sched get pods -l app=cruncher --field-selector=status.phase=Pending --no-headers 2>/dev/null | wc -l)
[ "$PEND" -eq $((2-EXP)) ] || { echo "unexpected number of Pending pods"; exit 1; }
exit 0
