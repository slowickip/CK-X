#!/bin/bash
D=/tmp/exam/q1; [ -f $D/contexts.txt ] || { echo "contexts.txt missing"; exit 1; }
diff <(sed 's/[[:space:]]*$//' $D/contexts.txt | grep -v '^$' | sort) <(printf "audit\ndev-east\nprod-west\nstaging-east\n") >/dev/null || { echo "contexts.txt content wrong"; exit 1; }
exit 0
