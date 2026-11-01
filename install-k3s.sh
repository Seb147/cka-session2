#!/usr/bin/env bash
# Installation d'un cluster k3s local (single-node) pour les exercices CKA.
# k3s embarque le contrôleur NetworkPolicy de kube-router (activé par défaut
# avec le backend flannel), donc les Network Policies sont supportées.
set -euo pipefail

curl -sfL https://get.k3s.io | sudo INSTALL_K3S_CHANNEL=stable sh -s - --write-kubeconfig-mode 644

# Configuration kubectl pour l'utilisateur courant
mkdir -p ~/.kube
sudo cp /etc/rancher/k3s/k3s.yaml ~/.kube/config
sudo chown "$USER":"$USER" ~/.kube/config
export KUBECONFIG=~/.kube/config

# Completion kubectl (bash)
if ! grep -q "kubectl completion" ~/.bashrc; then
  echo "source <(kubectl completion bash)" >> ~/.bashrc
  echo "alias k=kubectl" >> ~/.bashrc
  echo "complete -o default -F __start_kubectl k" >> ~/.bashrc
fi

echo
echo "=== Vérification du cluster ==="
kubectl get nodes -o wide
kubectl get pods -A
