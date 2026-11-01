#!/bin/bash
set -euxo pipefail

# Kubernetes prerequisites for the participant VMs
# (https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)

# Disable swap (required by kubelet)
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

# Install containerd with systemd cgroup driver
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y containerd apt-transport-https ca-certificates curl gpg
mkdir -p /etc/containerd
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl enable --now containerd

# Install kubeadm, kubelet and kubectl (latest stable minor version)
K8S_MINOR="$(curl -fsSL https://dl.k8s.io/release/stable.txt | cut -d. -f1-2)"
mkdir -p /etc/apt/keyrings
curl -fsSL "https://pkgs.k8s.io/core:/stable:/v$K8S_MINOR/deb/Release.key" | gpg --dearmor -o /etc/apt/keyrings/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v$K8S_MINOR/deb/ /" > /etc/apt/sources.list.d/kubernetes.list
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl
