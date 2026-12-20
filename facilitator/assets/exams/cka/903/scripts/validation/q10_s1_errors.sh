#!/bin/bash
F=/tmp/exam/q10/errors.log; [ -s $F ] || { echo "errors.log missing"; exit 1; }
[ "$(grep -c . $F)" -ge 2 ] || exit 1
grep -v 'ERROR payment timeout' $F | grep -q . && { echo "errors.log contains other lines (wrong container or filter)"; exit 1; }
exit 0
