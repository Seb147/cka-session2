# ============================================
# EKS Node Group Scheduler — SSM Automation Document
# ============================================
resource "aws_ssm_document" "eks_nodegroup_scale" {
  name            = "${module.labels.id}-eks-nodegroup-scale"
  document_type   = "Automation"
  document_format = "JSON"
  content = jsonencode({
    schemaVersion = "0.3"
    description   = "Scale EKS node group to specified size"
    parameters = {
      ClusterName = {
        type        = "String"
        description = "EKS Cluster Name"
      }
      NodeGroupName = {
        type        = "String"
        description = "EKS Node Group Name"
      }
      DesiredSize = {
        type        = "Integer"
        description = "Desired number of nodes (0 to stop, original size to start)"
      }
    }
    mainSteps = [
      {
        name   = "ScaleNodeGroup"
        action = "aws:executeAwsApi"
        inputs = {
          Service       = "eks"
          Api           = "UpdateNodegroupConfig"
          clusterName   = "{{ ClusterName }}"
          nodegroupName = "{{ NodeGroupName }}"
          scalingConfig = {
            desiredSize = "{{ DesiredSize }}"
          }
        }
        outputs = [
          {
            Name     = "UpdateId"
            Selector = "$.update.id"
            Type     = "String"
          }
        ]
      }
    ]
  })
}

# ============================================
# IAM Role for EKS SSM Automation
# ============================================
resource "aws_iam_role" "eks_ssm_automation" {
  name = "${module.labels.id}-eks-ssm-automation-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "ssm.amazonaws.com" }
      }
    ]
  })

  tags = module.labels.tags
}

# Policy for SSM to scale EKS node groups
resource "aws_iam_role_policy" "eks_ssm_control" {
  name = "${module.labels.id}-eks-ssm-control"
  role = aws_iam_role.eks_ssm_automation.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "eks:UpdateNodegroupConfig",
          "eks:DescribeNodegroup"
        ]
        Effect   = "Allow"
        Resource = "arn:aws:eks:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:nodegroup/${module.eks.cluster_name}/*/*"
      }
    ]
  })
}

# ============================================
# EventBridge Scheduler IAM Role for EKS
# ============================================
resource "aws_iam_role" "eks_scheduler" {
  name = "${module.labels.id}-eks-scheduler-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "scheduler.amazonaws.com" }
      }
    ]
  })

  tags = module.labels.tags
}

# Allow EventBridge Scheduler to invoke EKS SSM Automation
resource "aws_iam_role_policy" "eks_scheduler_policy" {
  name = "${module.labels.id}-eks-scheduler-policy"
  role = aws_iam_role.eks_scheduler.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ssm:StartAutomationExecution"
        ]
        Effect = "Allow"
        Resource = [
          "arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:automation-definition/${aws_ssm_document.eks_nodegroup_scale.name}:*"
        ]
      },
      {
        Action = [
          "iam:PassRole"
        ]
        Effect = "Allow"
        Resource = [
          aws_iam_role.eks_ssm_automation.arn
        ]
      }
    ]
  })
}

# ============================================
# EventBridge Schedules for EKS Node Groups
# ============================================

# Scale node groups to 0 in the evening (weekdays)
resource "aws_scheduler_schedule" "eks_scale_down" {
  for_each = module.eks.eks_managed_node_groups

  name                         = "${module.labels.id}-eks-${each.key}-scale-down"
  description                  = "Scale EKS node group ${each.key} to 0 nodes in the evening"
  schedule_expression          = "cron(0 ${var.stop_hour} ? * MON-FRI *)"
  schedule_expression_timezone = var.timezone
  state                        = "DISABLED"
  group_name                   = aws_scheduler_schedule_group.default.name

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ssm:startAutomationExecution"
    role_arn = aws_iam_role.eks_scheduler.arn

    input = jsonencode({
      DocumentName = aws_ssm_document.eks_nodegroup_scale.name
      Parameters = {
        ClusterName   = [module.eks.cluster_name]
        NodeGroupName = [split(":", each.value.node_group_id)[1]]
        DesiredSize   = ["0"]
      }
    })
  }
}

# Scale node groups back up in the morning (weekdays)
resource "aws_scheduler_schedule" "eks_scale_up" {
  for_each = module.eks.eks_managed_node_groups

  name                         = "${module.labels.id}-eks-${each.key}-scale-up"
  description                  = "Scale EKS node group ${each.key} to ${var.node_groups[each.key].desired_size} nodes in the morning"
  schedule_expression          = "cron(0 ${var.start_hour} ? * MON-FRI *)"
  schedule_expression_timezone = var.timezone
  state                        = "DISABLED"
  group_name                   = aws_scheduler_schedule_group.default.name

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ssm:startAutomationExecution"
    role_arn = aws_iam_role.eks_scheduler.arn

    input = jsonencode({
      DocumentName = aws_ssm_document.eks_nodegroup_scale.name
      Parameters = {
        ClusterName   = [module.eks.cluster_name]
        NodeGroupName = [split(":", each.value.node_group_id)[1]]
        DesiredSize   = [tostring(var.node_groups[each.key].desired_size)]
      }
    })
  }
}
