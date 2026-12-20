#!/bin/bash
kubectl -n autoscale get hpa.v2.autoscaling apache-server -o json 2>/dev/null | jq -e '.spec.behavior.scaleDown.stabilizationWindowSeconds==30' >/dev/null
