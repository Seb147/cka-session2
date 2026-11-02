#!/bin/bash

echo "🔧 Ensuring SSH client and key permissions ..."
if ! command -v ssh >/dev/null 2>&1; then
  sudo apt-get update -qq
  sudo apt-get install -y -qq openssh-client
fi
chmod 600 /home/coder/.ssh/id_rsa 2>/dev/null || true
