################################################################################
# Participant VMs — 3 instances per participant (1 control-plane + 2 workers)
#
# The EKS cluster stays available as the shared/demonstration cluster. In
# addition, each participant (variable `participants`, fed by PARTICIPANTS in
# .gitlab-ci.yml) gets 3 Ubuntu VMs prepared to deploy its own k3s
# cluster, as required by the practical works in formation/tp (static pods,
# cluster upgrade, etcd backup, control-plane troubleshooting, ...).
################################################################################

variable "participant_instance_type" {
  type        = string
  description = "EC2 instance type of the participant Kubernetes VMs"
  default     = "t3.large"
}

locals {
  # DNS-safe identifier per participant (same normalization as namespaces)
  participant_ids = [
    for participant in local.participants_list :
    lower(replace(replace(replace(replace(trimspace(participant), " ", "-"), ".", "-"), "_", "-"), "@", "-"))
    if trimspace(participant) != ""
  ]

  participant_roles = ["control-plane", "worker-1", "worker-2"]

  participant_vms = merge([
    for participant in local.participant_ids : {
      for role in local.participant_roles :
      "${participant}-${role}" => {
        participant = participant
        role        = role
      }
    }
  ]...)
}

# Dedicated security group: full node-to-node traffic for the kubeadm cluster
# (apiserver 6443, etcd 2379-2380, kubelet 10250-10259, CNI overlay/vxlan...)
# plus full access from the workstation (SSH bastion, kubeconfig, NodePorts).
module "participant_security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = "${module.labels.id}-participants"
  description = "Security group for the participant Kubernetes VMs"
  vpc_id      = local.vpc_id

  ingress_with_source_security_group_id = [
    {
      rule                     = "all-all"
      description              = "All traffic from the workstation (SSH, kube-apiserver, NodePorts, Ingress)"
      source_security_group_id = module.security_group.security_group_id
    }
  ]

  egress_with_cidr_blocks = [{
    cidr_blocks = "0.0.0.0/0"
    rule        = "all-all"
  }]

  tags = module.labels.tags
}

# Node-to-node traffic between the participant VMs of the same cluster
# (apiserver 6443, etcd 2379-2380, kubelet 10250-10259, CNI overlay/vxlan...).
# Declared as a standalone rule to let the SG reference itself.
resource "aws_security_group_rule" "participant_node_to_node" {
  type        = "ingress"
  from_port   = 0
  to_port     = 0
  protocol    = "-1"
  description = "All traffic between the participant nodes (k3s node-to-node)"

  security_group_id        = module.participant_security_group.security_group_id
  source_security_group_id = module.participant_security_group.security_group_id
}

module "participant_instances" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  for_each = local.participant_vms

  name = "${module.labels.id}-${each.key}"

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.participant_instance_type
  availability_zone           = local.az
  subnet_id                   = local.subnet_id
  vpc_security_group_ids      = [module.participant_security_group.security_group_id]
  associate_public_ip_address = true
  disable_api_stop            = false

  key_name = module.key_pair.key_pair_name

  create_iam_instance_profile = false

  # Prerequisites to deploy a k3s cluster (swap disabled, kernel modules,
  # sysctls, curl — see howto.md for the k3s install steps)
  user_data                   = base64encode(templatefile("${path.root}/templates/participant_user_data.sh.tpl", {}))
  user_data_replace_on_change = true

  enable_volume_tags = true
  root_block_device = {
    type                  = "gp3"
    size                  = 30
    encrypted             = true
    delete_on_termination = true
  }
  metadata_options = {
    http_tokens = "required"
  }

  tags = merge(module.labels.tags, {
    participant = each.value.participant
    role        = each.value.role
  })
}

locals {
  # One cluster description per participant, consumed by Ansible (nginx
  # routing, inventory) via generated/terraform.yml
  participant_clusters = [
    for participant in local.participant_ids : {
      name          = participant
      control_plane = module.participant_instances["${participant}-control-plane"].private_ip
      nodes = [
        module.participant_instances["${participant}-control-plane"].private_ip,
        module.participant_instances["${participant}-worker-1"].private_ip,
        module.participant_instances["${participant}-worker-2"].private_ip
      ]
    }
  ]

  # Entry point per participant (control-plane), used for Nginx port routing
  participant_hosts = [
    for cluster in local.participant_clusters : {
      name = cluster.name
      ip   = cluster.control_plane
    }
  ]

  # Flat list of participant VMs for the Ansible inventory
  participant_vms_for_inventory = [
    for key, vm in local.participant_vms : {
      participant = vm.participant
      role        = vm.role
      name        = "${module.labels.id}-${key}"
      ip          = module.participant_instances[key].private_ip
      public_ip   = module.participant_instances[key].public_ip
    }
  ]
}

# Per-participant DNS records pointing to the workstation, which routes the
# HTTP traffic to each participant Kubernetes Ingress (NodePort 80)
resource "aws_route53_record" "participant_records" {
  for_each = toset(local.participant_ids)

  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "${each.value}.${local.dns_name}"
  type    = "A"
  ttl     = 300
  records = [aws_eip.eip.public_ip]
}
