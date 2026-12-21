#!/bin/bash
# Accepts a classic sidecar (2nd entry in containers) or a native one (initContainer with restartPolicy: Always)
kubectl -n blog get deploy wordpress -o json 2>/dev/null | jq -e '.spec.template.spec as $s |
 def mounted($v): any(.volumeMounts[]?; .name==$v and .mountPath=="/var/log");
 def sidecar($v): .name=="sidecar" and .image=="busybox:stable" and mounted($v);
 any($s.volumes[]?; .emptyDir!=null and .name as $v |
   any($s.containers[]; .name=="wordpress" and mounted($v))
   and ( (($s.containers|length)==2 and any($s.containers[]; sidecar($v)))
      or (($s.containers|length)==1 and any($s.initContainers[]?; sidecar($v) and .restartPolicy=="Always")) ))' >/dev/null
