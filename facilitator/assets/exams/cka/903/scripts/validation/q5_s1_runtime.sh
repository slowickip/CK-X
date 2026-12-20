#!/bin/bash
ssh node01 'sysctl -n net.ipv4.ip_forward net.bridge.bridge-nf-call-iptables net.ipv6.conf.all.forwarding net.netfilter.nf_conntrack_max' </dev/null | tr '\n' ' ' | grep -q '^1 1 1 131072 ' || { echo "runtime values wrong"; exit 1; }
