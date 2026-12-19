#!/bin/bash
# Q11 kubeadm upgrade: point the controlplane apt repo at the next minor (v1.38)
ssh controlplane "sudo sed -i -E 's#/v1\.[0-9]+/deb/#/v1.38/deb/#' /etc/apt/sources.list.d/kubernetes.list && sudo apt-get update -qq" </dev/null >/dev/null 2>&1 \
  && echo "q11: apt repo on controlplane now points to v1.38" || echo "q11: WARNING could not switch apt repo"
echo "q11 setup done"
