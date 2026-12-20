#!/bin/bash
[ "$(tr -d '[:space:]' < /tmp/exam/q10/top-pod.txt 2>/dev/null)" = "cpu-hog" ] || { echo "top-pod.txt should name the highest-CPU pod"; exit 1; }
