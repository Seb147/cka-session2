[workstation]
${workstation_ip} ansible_user=ubuntu ansible_ssh_private_key_file=${key_path}

[participants]
%{ for vm in participant_vms ~}
${vm.ip} ansible_user=ubuntu ansible_ssh_private_key_file=${key_path} participant=${vm.participant} role=${vm.role}
%{ endfor ~}

[participants:vars]
ansible_ssh_common_args="-o ProxyCommand='ssh -W %h:%p -i ${key_path} -o StrictHostKeyChecking=no ubuntu@${workstation_ip}'"
