locals {
  ansible_directory = "../ansible"
  ansible_generated = "${local.ansible_directory}/generated"
}

resource "local_file" "private_key" {
  content         = module.key_pair.private_key_pem
  filename        = "${local.ansible_generated}/id_rsa"
  file_permission = 0400
}

resource "local_file" "inventory" {
  content = templatefile("${path.root}/templates/inventory.tpl", {
    workstation_ip = aws_eip.eip.public_ip
    key_path       = abspath(local_file.private_key.filename)
    participant_vms = [
      for vm in local.participant_vms_for_inventory : {
        ip          = vm.ip
        participant = vm.participant
        role        = vm.role
      }
    ]
  })
  filename = "${local.ansible_directory}/inventory"
}

resource "local_file" "dns" {
  content = yamlencode({
    dns_name             = aws_route53_record.record.name
    training_name        = var.training_name
    training_subtitle    = var.training_subtitle
    participants         = [for participant in split(",", var.participants) : trimspace(participant)]
    code_server_password = random_password.code_server.result
    # One entry per participant pointing to the control-plane VM
    participant_hosts = local.participant_hosts
    # Full cluster description per participant (control-plane + workers)
    participant_clusters = local.participant_clusters
    # Per-participant DNS records (routed by Nginx to the K8s Ingress)
    participant_dns_records = [
      for record in aws_route53_record.participant_records : record.name
    ]
  })
  filename = "${local.ansible_generated}/terraform.yml"
}

output "dns_name" {
  value       = aws_route53_record.record.name
  description = "DNS name of the workstation"
}
