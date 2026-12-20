#!/bin/bash
kubectl -n blog get deploy wordpress -o json 2>/dev/null | jq -e '.spec.template.spec as $s |
 any($s.volumes[]?; .emptyDir!=null and .name as $v |
   any($s.containers[]; .name=="wordpress" and any(.volumeMounts[]?; .name==$v and .mountPath=="/var/log"))
   and any($s.containers[]; .name=="sidecar" and .image=="busybox:stable" and any(.volumeMounts[]?; .name==$v and .mountPath=="/var/log")))
 and (($s.containers|length)==2)' >/dev/null
