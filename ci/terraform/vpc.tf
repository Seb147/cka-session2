data "aws_availability_zones" "available" {}

locals {
  azs    = data.aws_availability_zones.available.names
  az     = element(local.azs, 0)
}





# Need a VPCs
variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR"
  default     = "10.0.0.0/16"
}

#tfsec:ignore:aws-ec2-require-vpc-flow-logs-for-all-vpcs
#tfsec:ignore:aws-ec2-no-excessive-port-access
#tfsec:ignore:aws-ec2-no-public-ingress-acl
module "vpc" {
  source  = "terraform-aws-modules/vpc/aws"
  version = "~> 5.0"

  name = module.labels.id
  cidr = var.vpc_cidr

  azs             = local.azs
  private_subnets = [for k, v in local.azs : cidrsubnet(var.vpc_cidr, 8, k)]
  public_subnets  = [for k, v in local.azs : cidrsubnet(var.vpc_cidr, 8, k + 4)]
  intra_subnets   = [for k, v in local.azs : cidrsubnet(var.vpc_cidr, 8, k + 20)]

  enable_nat_gateway            = true
  single_nat_gateway            = true
  enable_ipv6                   = false
  create_egress_only_igw        = true
  map_public_ip_on_launch       = false
  manage_default_security_group = true

  public_subnet_tags = {
    "Tier" = "public"
  }
  private_subnet_tags = {
    "Tier" = "private"
  }
  intra_subnet_tags = {
    "Tier" = "intra"
  }

  tags = module.labels.tags
}

locals {
  vpc_id = module.vpc.vpc_id
  subnet_id = element(module.vpc.public_subnets, 0)
}


