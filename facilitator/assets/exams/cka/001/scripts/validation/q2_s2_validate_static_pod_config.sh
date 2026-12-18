#!/bin/bash
# Validate static pod configuration (image and port) on node01
NODE="node01"
POD_NAME="static-web"
EXPECTED_IMAGE="nginx:1.19"
MANIFEST_PATH="/etc/kubernetes/manifests/static-web.yaml"
MANIFEST=$(ssh "$NODE" "sudo cat $MANIFEST_PATH" 2>/dev/null)

if [ -z "$MANIFEST" ]; then
    echo "❌ Static pod manifest not found at $MANIFEST_PATH on $NODE"
    exit 1
fi
if ! grep -qE "image: *[\"']?${EXPECTED_IMAGE}" <<<"$MANIFEST"; then
    echo "❌ Static pod does not use image ${EXPECTED_IMAGE}"
    exit 1
fi
if ! grep -q "containerPort: 80" <<<"$MANIFEST"; then
    echo "❌ Static pod does not expose containerPort 80"
    exit 1
fi
IMAGE=$(kubectl get pod "${POD_NAME}-${NODE}" -n default -o jsonpath='{.spec.containers[0].image}' 2>/dev/null)
if [ "$IMAGE" != "$EXPECTED_IMAGE" ]; then
    echo "❌ Running static pod image is '${IMAGE:-none}', expected ${EXPECTED_IMAGE}"
    exit 1
fi
echo "✅ Static pod manifest has the correct configuration"
exit 0
