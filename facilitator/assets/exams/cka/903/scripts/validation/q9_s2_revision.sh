#!/bin/bash
R=$(kubectl -n ops-b get deploy api-gw -o jsonpath='{.metadata.annotations.deployment\.kubernetes\.io/revision}')
[ "$(tr -d '[:space:]' < /tmp/exam/q9/revision.txt 2>/dev/null)" = "$R" ] || { echo "revision.txt should be $R"; exit 1; }
