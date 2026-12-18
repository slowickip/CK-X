#!/bin/bash
# Setup for Question 2: Static Pod on node01
# Remove any existing static pod manifest with the same name on the node
ssh node01 'sudo mkdir -p /etc/kubernetes/manifests && sudo rm -f /etc/kubernetes/manifests/static-web.yaml'
exit 0
