#!/bin/bash
set -euxo pipefail

# Prerequisites to deploy a k3s cluster on the participant VMs
# (https://docs.k3s.io/)

# Disable swap (required by kubelet, embedded in k3s)
swapoff -a
sed -i.bak '/\sswap\s/ s/^/#/' /etc/fstab

# Load required kernel modules
mkdir -p /etc/modules-load.d
printf '%s\n' overlay br_netfilter > /etc/modules-load.d/k8s.conf
modprobe overlay
modprobe br_netfilter

# Sysctl settings required by Kubernetes
cat > /etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-iptables  = 1
net.bridge.bridge-nf-call-ip6tables = 1
net.ipv4.ip_forward                 = 1
EOF
sysctl --system

# curl is required by the k3s install script
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y curl
