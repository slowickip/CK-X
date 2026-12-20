#!/bin/bash
[ "$(kubectl -n backend get netpol -o name | wc -l)" -eq 1 ] || { echo "extra policies in backend"; exit 1; }
