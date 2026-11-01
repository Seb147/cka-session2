################################################################################
# Kubeconfig for local kubectl access (WSL / workstation)
################################################################################

resource "local_file" "kubeconfig" {
  content = yamlencode({
    apiVersion = "v1"
    kind       = "Config"
    preferences = {}
    clusters = [
      {
        name = module.eks.cluster_name
        cluster = {
          server                   = module.eks.cluster_endpoint
          certificate-authority-data = module.eks.cluster_certificate_authority_data
        }
      }
    ]
    users = [
      {
        name = "${module.eks.cluster_name}-training"
        user = {
          exec = {
            apiVersion = "client.authentication.k8s.io/v1beta1"
            command    = "aws"
            args = [
              "eks",
              "get-token",
              "--cluster-name",
              module.eks.cluster_name,
              "--region",
              var.region,
              "--output",
              "json"
            ]
            env = [
              {
                name  = "AWS_ACCESS_KEY_ID"
                value = module.training_user.iam_access_key_id
              },
              {
                name  = "AWS_SECRET_ACCESS_KEY"
                value = module.training_user.iam_access_key_secret
              }
            ]
          }
        }
      }
    ]
    contexts = [
      {
        name = module.eks.cluster_name
        context = {
          cluster = module.eks.cluster_name
          user    = "${module.eks.cluster_name}-training"
        }
      }
    ]
    current-context = module.eks.cluster_name
  })

  filename        = "${local.ansible_generated}/kubeconfig"
  file_permission = "0600"
}

output "kubeconfig_path" {
  value       = abspath(local_file.kubeconfig.filename)
  description = "Path to the generated kubeconfig for local kubectl access"
}

output "kubeconfig" {
  value       = local_file.kubeconfig.content
  description = "Kubeconfig content to save locally (e.g. ~/.kube/config)"
  sensitive   = true
}

output "kubectl_instructions" {
  description = "How to use kubectl from the local WSL environment"
  value       = <<-EOT
    1. Install the AWS CLI and kubectl in WSL if not already present.
    2. Export the kubeconfig:
       export KUBECONFIG=${abspath(local_file.kubeconfig.filename)}
    3. Verify access:
       kubectl get nodes
    Cluster: ${module.eks.cluster_name} (region ${var.region})
    The kubeconfig uses the shared training IAM user credentials embedded in
    the exec block, so no local AWS profile is required.
  EOT
}
