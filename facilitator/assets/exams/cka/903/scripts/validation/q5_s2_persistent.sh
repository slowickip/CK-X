#!/bin/bash
ssh node01 'test -f /etc/sysctl.d/99-cka.conf && for k in "net.ipv4.ip_forward *= *1" "net.bridge.bridge-nf-call-iptables *= *1" "net.ipv6.conf.all.forwarding *= *1" "net.netfilter.nf_conntrack_max *= *131072"; do grep -Eq "^ *$k *$" /etc/sysctl.d/99-cka.conf || exit 1; done' </dev/null || { echo "/etc/sysctl.d/99-cka.conf incomplete"; exit 1; }
