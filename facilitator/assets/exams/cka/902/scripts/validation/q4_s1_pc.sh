#!/bin/bash
kubectl get pc high-priority -o json 2>/dev/null | jq -e '.value==741999 and ((.globalDefault//false)==false)' >/dev/null
