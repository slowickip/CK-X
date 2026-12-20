#!/bin/bash
for i in 1 2 3; do curl -s --max-time 5 http://node01:30080 | grep -qi 'welcome to nginx' && exit 0; sleep 2; done
echo "http://node01:30080 not serving nginx"; exit 1
