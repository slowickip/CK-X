#!/bin/bash
# Validate that the static pod manifest exists on node01 and the kubelet runs it
NODE="node01"
POD_NAME="static-web"
MANIFEST_PATH="/etc/kubernetes/manifests/static-web.yaml"
MANIFEST=$(ssh "$NODE" "sudo cat $MANIFEST_PATH" 2>/dev/null)

if [ -z "$MANIFEST" ]; then
    echo "❌ Static pod manifest file not found at $MANIFEST_PATH on $NODE"
    exit 1
fi
if ! grep -q "kind: Pod" <<<"$MANIFEST"; then
    echo "❌ Static pod manifest is not configured as a Pod resource"
    exit 1
fi
if ! grep -q "name: ${POD_NAME}" <<<"$MANIFEST"; then
    echo "❌ Static pod manifest does not have the correct pod name: ${POD_NAME}"
    exit 1
fi
# The kubelet creates a mirror pod named <pod>-<node>
PHASE=$(kubectl get pod "${POD_NAME}-${NODE}" -n default -o jsonpath='{.status.phase}' 2>/dev/null)
if [ "$PHASE" != "Running" ]; then
    echo "❌ Mirror pod ${POD_NAME}-${NODE} is not Running (phase: ${PHASE:-missing})"
    exit 1
fi
echo "✅ Static pod ${POD_NAME} is defined on ${NODE} and running"
exit 0
