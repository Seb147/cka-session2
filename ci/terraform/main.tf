provider "aws" {
  region = var.region

  default_tags {
    tags = module.labels.tags
  }
}

data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["ubuntu/*ubuntu*24.04*amd64-server*"]
  }
}

data "aws_route53_zone" "zone" {
  name = "formations.neosoft-training.fr"
}

module "key_pair" {
  source  = "terraform-aws-modules/key-pair/aws"
  version = "~> 2.0"

  key_name           = module.labels.id
  create_private_key = true
}

locals {
  dns_name = replace(var.training_dns_name, " ", "-")
  instance_size = {
    small  = "c5.xlarge"
    medium = "c5.2xlarge"
    large  = "c5.4xlarge"
  }
}

resource "random_password" "code_server" {
  length  = 16
  special = false
}

module "workstation" {
  source  = "terraform-aws-modules/ec2-instance/aws"
  version = "~> 6.0"

  name = module.labels.id

  ami                         = data.aws_ami.ubuntu.id
  instance_type               = local.instance_size[var.instance_size]
  availability_zone           = local.az
  subnet_id                   = local.subnet_id
  vpc_security_group_ids      = [module.security_group.security_group_id]
  associate_public_ip_address = true
  disable_api_stop            = false

  key_name = module.key_pair.key_pair_name

  create_iam_instance_profile = false

  user_data_replace_on_change = true

  enable_volume_tags = true
  root_block_device = {
    type                  = "gp3"
    size                  = 50
    encrypted             = true
    delete_on_termination = true
  }
  metadata_options = {
    http_tokens = "required"
  }
}

module "security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "~> 5.0"

  name        = module.labels.id
  description = "Security group for EC2 instances"
  vpc_id      = local.vpc_id

  ingress_with_cidr_blocks = [{
    cidr_blocks = "0.0.0.0/0"
    rule        = "all-tcp"
  }]
  egress_with_cidr_blocks = [{
    cidr_blocs = "0.0.0.0/0"
    rule       = "all-all"
  }]
}

resource "aws_eip" "eip" {
  instance = module.workstation.id
  domain   = "vpc"
}

resource "aws_route53_record" "record" {
  zone_id = data.aws_route53_zone.zone.zone_id
  name    = "${local.dns_name}.${data.aws_route53_zone.zone.name}"
  type    = "A"
  ttl     = 300
  records = [aws_eip.eip.public_ip]
}
