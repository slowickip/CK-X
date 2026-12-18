#!/bin/bash
exec >> /proc/1/fd/1 2>&1

# cleanup-exam-env.sh
#
# Cleans up the jumphost after an exam. The Kubernetes cluster itself is not touched here:
# it lives in Multipass VMs and is rolled back to its clean snapshot when the next exam starts
# (see prepare-exam-env.sh), so a finished exam can still be inspected until then.

log() {
  echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1"
}

log "Starting exam environment cleanup"

log "Cleaning up docker environment"
docker system prune -a --volumes -f > /dev/null 2>&1
docker network prune -f > /dev/null 2>&1

log "Removing exam directories"
rm -rf /tmp/exam-env /tmp/exam /tmp/exam-assets

log "Exam environment cleanup completed successfully"
exit 0
