#!/bin/bash
kubectl -n sched get deploy cruncher -o json 2>/dev/null | jq -e '
 .spec.replicas==2 and
 (.spec.template.spec as $s | .spec.template.metadata.labels as $l |
  $l.app=="cruncher" and $l.id=="burst-7" and $s.priorityClassName=="critical-batch"
  and $s.containers[0].image=="nginx:1.27-alpine"
  and any($s.affinity.nodeAffinity.requiredDuringSchedulingIgnoredDuringExecution.nodeSelectorTerms[].matchExpressions[];
          .key=="tier" and .operator=="In" and .values==["compute"])
  and any($s.affinity.podAntiAffinity.requiredDuringSchedulingIgnoredDuringExecution[];
          .topologyKey=="kubernetes.io/hostname" and .labelSelector.matchLabels.app=="cruncher"))' >/dev/null
