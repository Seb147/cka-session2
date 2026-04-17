#!/bin/bash

echo "🔧 Configuring kubeconfig ..."
~/.local/bin/mise x -- aws eks update-kubeconfig --region "{{ aws_region }}" --name "{{ cluster_name }}"
