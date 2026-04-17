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
    trainer_email  = var.trainer_email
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
    participant_hosts    = var.participant_hosts
  })
  filename = "${local.ansible_generated}/terraform.yml"
}

output "dns_name" {
  value       = aws_route53_record.record.name
  description = "DNS name of the workstation"
}
