#!/bin/bash
exec >> /proc/1/fd/1 2>&1

# prepare-exam-env.sh <worker-nodes> <exam-id>
#
# Prepares the exam on the real kubeadm cluster running in Multipass VMs:
#   1. asks the host agent (on the Mac) to roll every node back to the clean snapshot
#   2. syncs kubeconfig / SSH key / node IPs from /opt/ckx
#   3. downloads the lab assets and runs the question setup scripts

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

NUMBER_OF_NODES=${1:-1}
EXAM_ID=${2:-""}
CKX_AGENT_URL=${CKX_AGENT_URL:-http://host.docker.internal:9999}
CKX_RESET_ON_PREPARE=${CKX_RESET_ON_PREPARE:-true}

echo "Exam ID: $EXAM_ID"
echo "Worker nodes requested by lab: $NUMBER_OF_NODES"

if ! [[ "$NUMBER_OF_NODES" =~ ^[0-9]+$ ]]; then
  log "ERROR: Number of nodes must be a positive integer"
  exit 1
fi

# Docker-in-jumphost is still used by the Docker labs
if ! docker info > /dev/null 2>&1; then
  log "Docker is not running, attempting to start it"
  dockerd > /dev/null 2>&1 &
  for i in {1..6}; do
    sleep 5
    docker info > /dev/null 2>&1 && { log "Docker started"; break; }
  done
fi

# 1. Reset the cluster to the clean snapshot
if [ "$CKX_RESET_ON_PREPARE" = "true" ]; then
  TOKEN=$(cat /opt/ckx/agent-token 2>/dev/null)
  if curl -fsS --max-time 5 "$CKX_AGENT_URL/health" > /dev/null 2>&1; then
    log "Restoring cluster snapshot via host agent (this takes about a minute)"
    if ! curl -fsS --max-time 900 -X POST -H "X-CKX-Token: $TOKEN" "$CKX_AGENT_URL/reset"; then
      log "ERROR: cluster reset failed"
      exit 1
    fi
  else
    log "WARNING: host agent not reachable at $CKX_AGENT_URL - cluster NOT reset."
    log "WARNING: start it with ./ckx start (or ./ckx agent), or run ./ckx reset manually."
  fi
fi

# 2. Pick up kubeconfig, SSH key and node IPs
/usr/local/bin/ckx-sync || exit 1
export KUBECONFIG=/home/candidate/.kube/kubeconfig

AVAILABLE_WORKERS=$(( $(wc -l < /opt/ckx/hosts) - 1 ))
if [ "$AVAILABLE_WORKERS" -lt "$NUMBER_OF_NODES" ]; then
  log "WARNING: this lab expects $NUMBER_OF_NODES worker node(s), the cluster has $AVAILABLE_WORKERS."
  log "WARNING: recreate the cluster with: CKX_WORKERS=$NUMBER_OF_NODES ./ckx cluster up"
fi

# 3. Lab assets
curl -fsS "facilitator:3000/api/v1/exams/$EXAM_ID/assets" -o /tmp/assets.tar.gz
rm -rf /tmp/exam-assets && mkdir -p /tmp/exam-assets
tar -xzf /tmp/assets.tar.gz -C /tmp/exam-assets
rm -f /tmp/assets.tar.gz
find /tmp/exam-assets -type f -exec chmod +x {} \;
log "Exam assets downloaded and prepared"

for i in $(seq 1 120); do
  kubectl get nodes > /dev/null 2>&1 && break
  log "API server is not ready, retrying..."
  sleep 5
done
kubectl wait --for=condition=Ready nodes --all --timeout=300s
log "Cluster is ready"
kubectl get nodes -o wide

for script in /tmp/exam-assets/scripts/setup/q*_setup.sh; do
  [ -f "$script" ] || continue
  "$script" || log "WARNING: setup script $(basename "$script") exited with $?"
done

log "Exam environment preparation completed successfully"
exit 0
