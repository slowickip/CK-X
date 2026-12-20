#!/bin/bash
# Q5 persistent sysctl on node01
ssh node01 "sudo rm -f /etc/sysctl.d/*cka* /etc/sysctl.d/99-kubernetes-cri.conf.bak; sudo sysctl -w net.netfilter.nf_conntrack_max=65536 net.ipv6.conf.all.forwarding=0" </dev/null >/dev/null 2>&1
echo "q5 setup done"
