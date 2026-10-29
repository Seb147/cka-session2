################################################################################
# Kubernetes and Helm Providers Configuration
################################################################################
provider "kubernetes" {
  host                   = module.eks.cluster_endpoint
  cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

  exec {
    api_version = "client.authentication.k8s.io/v1beta1"
    command     = "aws"
    args = [
      "eks",
      "get-token",
      "--cluster-name",
      module.eks.cluster_name,
      "--region",
      var.region
    ]
  }
}

provider "helm" {
  kubernetes = {
    host                   = module.eks.cluster_endpoint
    cluster_ca_certificate = base64decode(module.eks.cluster_certificate_authority_data)

    exec = {
      api_version = "client.authentication.k8s.io/v1beta1"
      command     = "aws"
      args = [
        "eks",
        "get-token",
        "--cluster-name",
        module.eks.cluster_name,
        "--region",
        var.region
      ]
    }
  }
}



################################################################################
# Data Sources
################################################################################
data "http" "kubernetes_version" {
  url    = "https://endoflife.date/api/amazon-eks.json"
  method = "GET"
}

locals {
  kubernetes_version = jsondecode(data.http.kubernetes_version.response_body)[0].cycle
  participants_list  = [for participant in split(",", var.participants) : trimspace(participant)]
}

locals {
  node_groups_default_values = {
    iam_role_attach_cni_policy = true
    use_custom_launch_template = false
    remote_access = {
      ec2_ssh_key               = module.key_pair.key_pair_name
      source_security_group_ids = [module.security_group.security_group_id]
    }
  }

  node_groups = {
    for k, v in var.node_groups : k => merge(local.node_groups_default_values, v)
  }
}


#tfsec:ignore:aws-eks-no-public-cluster-access-to-cidr
#tfsec:ignore:aws-eks-enable-control-plane-logging
#tfsec:ignore:aws-eks-no-public-cluster-access
#tfsec:ignore:aws-ec2-enforce-launch-config-http-token-imds
module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name                   = module.labels.id
  kubernetes_version     = local.kubernetes_version
  endpoint_public_access = true

  # IPV6
  ip_family = "ipv4"

  # We are using the IRSA created below for permissions
  # However, we have to deploy with the policy attached FIRST (when creating a fresh cluster)
  # and then turn this off after the cluster/node group is created. Without this initial policy,
  # the VPC CNI fails to assign IPs and nodes cannot join the cluster
  # See https://github.com/aws/containers-roadmap/issues/1666 for more context
  # TODO - remove this policy once AWS releases a managed version similar to AmazonEKS_CNI_Policy (IPv4)
  create_cni_ipv6_iam_policy = false

  addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent              = true
      before_compute           = true
      service_account_role_arn = module.vpc_cni_irsa.iam_role_arn
      configuration_values = jsonencode({
        enableNetworkPolicy = "true"
        env = {
          # Reference docs https://docs.aws.amazon.com/eks/latest/userguide/cni-increase-ip-addresses.html
          ENABLE_PREFIX_DELEGATION = "true"
          WARM_PREFIX_TARGET       = "1"
        }
      })
    }
    aws-ebs-csi-driver = {
      most_recent              = true
      service_account_role_arn = module.ebs_csi_irsa_role.iam_role_arn
    }
  }

  vpc_id                   = module.vpc.vpc_id
  subnet_ids               = module.vpc.private_subnets
  control_plane_subnet_ids = module.vpc.intra_subnets

  additional_security_group_ids = [module.security_group.security_group_id]

  enable_cluster_creator_admin_permissions = true

  # Access Entry for shared training user (all participants use this)
  access_entries = {
    training_shared = {
      principal_arn = module.training_user.iam_user_arn
      type          = "STANDARD"

      policy_associations = {
        admin = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = {
            type = "cluster"
          }
        }
      }
    }
  }

  iam_role_use_name_prefix = true
  iam_role_name            = module.labels.id

  eks_managed_node_groups = local.node_groups

  # eks_managed_node_groups = {
  #   # Default node group - as provided by AWS EKS
  #   default_node_group = {
  #     ami_type       = "AL2023_x86_64_STANDARD"
  #     instance_types = ["t3.large", "t3.xlarge"]
  #     # We are using the IRSA created below for permissions
  #     # However, we have to deploy with the policy attached FIRST (when creating a fresh cluster)
  #     # and then turn this off after the cluster/node group is created. Without this initial policy,
  #     # the VPC CNI fails to assign IPs and nodes cannot join the cluster
  #     # See https://github.com/aws/containers-roadmap/issues/1666 for more context
  #     iam_role_attach_cni_policy = true
  #     # By default, the module creates a launch template to ensure tags are propagated to instances, etc.,
  #     # so we need to disable it to use the default template provided by the AWS EKS managed node group service
  #     use_custom_launch_template = false

  #     disk_size = 30

  #     # Remote access cannot be specified with a launch template
  #     remote_access = {
  #       ec2_ssh_key               = module.key_pair.key_pair_name
  #       source_security_group_ids = [module.security_group.security_group_id]
  #     }

  #     min_size     = 0
  #     desired_size = 3
  #     max_size     = 3

  #     labels = {
  #       stack = "apps"
  #     }

  #     tags = merge(module.labels.tags, { autoshutdown = "true" })
  #   }
  # }

  tags = module.labels.tags
}

################################################################################
# Supporting Resources
################################################################################
module "vpc_cni_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name_prefix      = "VPC-CNI-IRSA"
  attach_vpc_cni_policy = true
  vpc_cni_enable_ipv4   = true

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:aws-node"]
    }
  }

  tags = module.labels.tags
}

module "ebs_csi_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name             = "ebs-csi"
  attach_ebs_csi_policy = true

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:ebs-csi-controller-sa"]
    }
  }

  tags = module.labels.tags
}

module "external_dns_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name                     = "external-dns"
  attach_external_dns_policy    = true
  external_dns_hosted_zone_arns = [data.aws_route53_zone.zone.arn]

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["kube-system:external-dns"]
    }
  }

  tags = module.labels.tags
}

module "external_secrets_irsa_role" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.0"

  role_name                      = "external-secrets"
  attach_external_secrets_policy = true
  external_secrets_secrets_manager_arns = [
    "arn:aws:secretsmanager:${var.region}:${data.aws_caller_identity.current.account_id}:secret:*"
  ]

  oidc_providers = {
    main = {
      provider_arn               = module.eks.oidc_provider_arn
      namespace_service_accounts = ["external-secrets-system:external-secrets"]
    }
  }

  tags = module.labels.tags
}


################################################################################
# Tags for the ASG to support cluster-autoscaler scale up from 0
################################################################################

locals {

  # We need to lookup K8s taint effect from the AWS API value
  taint_effects = {
    NO_SCHEDULE        = "NoSchedule"
    NO_EXECUTE         = "NoExecute"
    PREFER_NO_SCHEDULE = "PreferNoSchedule"
  }

  cluster_autoscaler_label_tags = merge([
    for name, group in module.eks.eks_managed_node_groups : {
      for label_name, label_value in coalesce(group.node_group_labels, {}) : "${name}|label|${label_name}" => {
        autoscaling_group = group.node_group_autoscaling_group_names[0],
        key               = "k8s.io/cluster-autoscaler/node-template/label/${label_name}",
        value             = label_value,
      }
    }
  ]...)

  cluster_autoscaler_taint_tags = merge([
    for name, group in module.eks.eks_managed_node_groups : {
      for taint in coalesce(group.node_group_taints, []) : "${name}|taint|${taint.key}" => {
        autoscaling_group = group.node_group_autoscaling_group_names[0],
        key               = "k8s.io/cluster-autoscaler/node-template/taint/${taint.key}"
        value             = "${taint.value}:${local.taint_effects[taint.effect]}"
      }
    }
  ]...)

  cluster_autoscaler_asg_tags = merge(local.cluster_autoscaler_label_tags, local.cluster_autoscaler_taint_tags)

  security_groups = flatten([
    for _, i in module.eks.eks_managed_node_groups : [
      for j in i.node_group_resources : [
        j["remote_access_security_group_id"]
      ]
    ]
  ])

}

resource "aws_autoscaling_group_tag" "cluster_autoscaler_label_tags" {
  for_each = local.cluster_autoscaler_asg_tags

  autoscaling_group_name = each.value.autoscaling_group

  tag {
    key   = each.value.key
    value = each.value.value

    propagate_at_launch = false
  }
}

resource "aws_security_group_rule" "workstation_to_node" {
  count = 1

  type                     = "ingress"
  from_port                = 30000
  to_port                  = 32767
  protocol                 = "tcp"
  description              = "Access from workstation to every port in the NodePort range"
  source_security_group_id = module.security_group.security_group_id
  security_group_id        = local.security_groups[count.index]
}

resource "helm_release" "traefik_crds" {
  name             = "traefik-crds"
  chart            = "traefik-crds"
  repository       = "https://traefik.github.io/charts"
  version          = "1.14.0"
  namespace        = "kube-system"
  create_namespace = false

  values = [
    yamlencode({
      gatewayAPI = true
    })
  ]

  depends_on = [module.eks]
}

resource "helm_release" "traefik" {
  name             = "traefik"
  chart            = "traefik"
  repository       = "https://traefik.github.io/charts"
  version          = "39.0.0"
  namespace        = "traefik"
  create_namespace = true

  values = [
    yamlencode({
      service = {
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-type" : "nlb"
        }
      }
      ingressRoute = {
        dashboard = {
          enabled = true
        }
      }
    })
  ]

  depends_on = [helm_release.traefik_crds]
}


resource "helm_release" "metrics-server" {
  name       = "metrics-server"
  namespace  = "kube-system"
  repository = "https://kubernetes-sigs.github.io/metrics-server"
  chart      = "metrics-server"
  depends_on = [module.eks]
}

resource "helm_release" "external_dns" {
  name             = "external-dns"
  namespace        = "kube-system"
  repository       = "https://kubernetes-sigs.github.io/external-dns"
  chart            = "external-dns"
  version          = "1.15.0"
  create_namespace = false

  values = [
    yamlencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = module.external_dns_irsa_role.iam_role_arn
        }
      }
      provider = {
        name = "aws"
      }
      policy     = "sync"
      txtOwnerId = module.eks.cluster_name
      domainFilters = [
        data.aws_route53_zone.zone.name
      ]
    })
  ]

  depends_on = [module.eks]
}

resource "helm_release" "external_secrets" {
  name             = "external-secrets"
  namespace        = "external-secrets-system"
  repository       = "https://charts.external-secrets.io/"
  chart            = "external-secrets"
  version          = "1.3.2"
  create_namespace = true

  values = [
    yamlencode({
      serviceAccount = {
        annotations = {
          "eks.amazonaws.com/role-arn" = module.external_secrets_irsa_role.iam_role_arn
        }
      }
      installCRDs = true
    })
  ]

  depends_on = [module.eks]
}

resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  namespace        = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = "v1.17.2"
  create_namespace = true

  values = [
    yamlencode({
      crds = {
        enabled = true
      }
      # ClusterIssuers are deployed as extraObjects because kubernetes_manifest
      # cannot be used on a fresh deploy (provider config is unknown at plan time)
      # cert-manager's extras-objects template runs tpl() on each entry, so they
      # must be YAML strings
      extraObjects = [
        yamlencode({
          apiVersion = "cert-manager.io/v1"
          kind       = "ClusterIssuer"
          metadata = {
            name = "letsencrypt-staging"
            # Hook resources are excluded from the release manifest build, so
            # they are applied after the cert-manager CRDs from the same chart
            annotations = {
              "helm.sh/hook"               = "post-install,post-upgrade"
              "helm.sh/hook-delete-policy" = "before-hook-creation"
            }
          }
          spec = {
            acme = {
              server = "https://acme-staging-v02.api.letsencrypt.org/directory"
              email  = var.trainer_email
              privateKeySecretRef = {
                name = "letsencrypt-staging"
              }
              solvers = [
                {
                  http01 = {
                    ingress = {
                      ingressClassName = "traefik"
                    }
                  }
                }
              ]
            }
          }
        }),
        yamlencode({
          apiVersion = "cert-manager.io/v1"
          kind       = "ClusterIssuer"
          metadata = {
            name = "letsencrypt-prod"
            annotations = {
              "helm.sh/hook"               = "post-install,post-upgrade"
              "helm.sh/hook-delete-policy" = "before-hook-creation"
            }
          }
          spec = {
            acme = {
              server = "https://acme-v02.api.letsencrypt.org/directory"
              email  = var.trainer_email
              privateKeySecretRef = {
                name = "letsencrypt-prod"
              }
              solvers = [
                {
                  http01 = {
                    ingress = {
                      ingressClassName = "traefik"
                    }
                  }
                }
              ]
            }
          }
        })
      ]
    })
  ]

  depends_on = [module.eks]
}

################################################################################
# Participant Namespaces
################################################################################
resource "kubernetes_namespace_v1" "participant_namespaces" {
  for_each = toset(local.participants_list)

  metadata {
    name = lower(replace(replace(replace(each.value, " ", "-"), ".", "-"), "_", "-"))
  }

  depends_on = [module.eks]
}

################################################################################
# IAM Users and Policies
################################################################################
data "aws_iam_policy_document" "eks_user_policy" {
  statement {
    sid    = "EKSClusterAccess"
    effect = "Allow"
    actions = [
      "eks:DescribeCluster",
      "eks:ListClusters"
    ]
    # Construct ARN manually to avoid circular dependency
    resources = ["arn:aws:eks:${var.region}:${data.aws_caller_identity.current.account_id}:cluster/${module.labels.id}"]
  }

  statement {
    sid    = "EKSListClustersGlobal"
    effect = "Allow"
    actions = [
      "eks:ListClusters"
    ]
    resources = ["*"]
  }
}

resource "aws_iam_policy" "eks_user_policy" {
  name        = "${module.labels.id}-eks-access"
  description = "Minimal policy for accessing EKS cluster ${module.labels.id}"
  policy      = data.aws_iam_policy_document.eks_user_policy.json

  tags = module.labels.tags
}

# Single shared training user for all participants
module "training_user" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-user"
  version = "5.58.0"

  name                  = "${module.labels.id}-training"
  create_iam_access_key = true
  force_destroy         = true

  policy_arns = [aws_iam_policy.eks_user_policy.arn]

  tags = merge(module.labels.tags, { role = "training-shared" })
}

################################################################################
# Credentials for Ansible Deployment
################################################################################

# Shared AWS credentials file for Ansible to use
resource "local_file" "eks_credentials" {
  content = yamlencode({
    aws_region            = var.region
    cluster_name          = module.eks.cluster_name
    aws_access_key_id     = module.training_user.iam_access_key_id
    aws_secret_access_key = module.training_user.iam_access_key_secret
    note                  = "Shared credentials for all participants - Ansible will generate kubeconfigs"
  })
  filename        = "${local.ansible_generated}/eks-credentials.yml"
  file_permission = "0600"
}
