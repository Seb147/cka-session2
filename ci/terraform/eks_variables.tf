variable "node_groups" {
  type = map(object({
    ami_type        = optional(string, "AL2023_x86_64_STANDARD")
    instances_types = optional(list(string), ["t3.large", "t3.xlarge"])
    disk_size       = optional(number, 30)
    min_size        = optional(number, 0)
    desired_size    = optional(number, 3)
    max_size        = optional(number, 3)
    labels          = optional(map(string), {})
  }))
  default = {
    default_node_group = {
      min_size     = 0
      desired_size = 3
      max_size     = 3
      labels = {
        role = "apps"
      }
    }
  }
}
