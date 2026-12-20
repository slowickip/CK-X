#!/bin/bash
kubectl -n batch get job report -o json 2>/dev/null | jq -e '.spec.template.spec as $s |
 any($s.volumes[]?; .name=="shared" and .emptyDir!=null)
 and any($s.initContainers[]?; .name=="uploader" and .restartPolicy=="Always" and .image=="busybox:1.36" and any(.volumeMounts[]?; .name=="shared" and .mountPath=="/shared"))
 and any($s.containers[]; .name=="report" and any(.volumeMounts[]?; .name=="shared" and .mountPath=="/shared"))' >/dev/null
