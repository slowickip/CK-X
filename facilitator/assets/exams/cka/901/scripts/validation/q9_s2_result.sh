#!/bin/bash
F=/tmp/exam/q9/result.json; [ -s $F ] || { echo "result.json missing"; exit 1; }
IMG=$(kubectl -n fixme get deploy web -o jsonpath='{.spec.template.spec.containers[0].image}')
jq -e --arg img "$IMG" '.deployment=="web" and .readyReplicas==3 and .image==$img and (keys|length)==3' $F >/dev/null
