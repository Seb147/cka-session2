# ============================================
# EC2 Scheduler — EventBridge Scheduler Group
# ============================================
locals {
  # Workstation + all participant VMs follow the same start/stop schedule
  scheduled_instance_ids = concat(
    [module.workstation.id],
    [for key, vm in module.participant_instances : vm.id]
  )

  scheduled_instance_arns = concat(
    [module.workstation.arn],
    [for key, vm in module.participant_instances : vm.arn]
  )
}
resource "aws_scheduler_schedule_group" "default" {
  name = "${module.labels.id}-schedules"
}

# ============================================
# EC2 Scheduler — EventBridge Scheduler (SSM targets)
# ============================================
resource "aws_scheduler_schedule" "start" {
  name                         = "${module.labels.id}-start"
  schedule_expression          = "cron(0 ${var.start_hour} ? * MON-FRI *)"
  schedule_expression_timezone = var.timezone
  state                        = "ENABLED"
  group_name                   = aws_scheduler_schedule_group.default.name

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ssm:startAutomationExecution"
    role_arn = aws_iam_role.scheduler_ssm.arn

    input = jsonencode({
      DocumentName = aws_ssm_document.ec2_start_stop.name
      Parameters = {
        InstanceIds = local.scheduled_instance_ids
        Action      = ["start"]
      }
    })
  }
}

resource "aws_scheduler_schedule" "stop" {
  name                         = "${module.labels.id}-stop"
  schedule_expression          = "cron(0 ${var.stop_hour} ? * MON-FRI *)"
  schedule_expression_timezone = var.timezone
  state                        = "ENABLED"
  group_name                   = aws_scheduler_schedule_group.default.name

  flexible_time_window {
    mode = "OFF"
  }

  target {
    arn      = "arn:aws:scheduler:::aws-sdk:ssm:startAutomationExecution"
    role_arn = aws_iam_role.scheduler_ssm.arn

    input = jsonencode({
      DocumentName = aws_ssm_document.ec2_start_stop.name
      Parameters = {
        InstanceIds = local.scheduled_instance_ids
        Action      = ["stop"]
      }
    })
  }
}

# ============================================
# EC2 Scheduler — SSM Automation Document
# ============================================
resource "aws_ssm_document" "ec2_start_stop" {
  name            = "${module.labels.id}-ec2-start-stop"
  document_type   = "Automation"
  document_format = "JSON"
  content = jsonencode({
    schemaVersion = "0.3"
    description   = "Start or stop EC2 instance"
    parameters = {
      InstanceIds = {
        type        = "StringList"
        description = "EC2 Instance IDs"
      }
      Action = {
        type           = "String"
        description    = "Action: start or stop"
        allowedValues  = ["start", "stop"]
        allowedPattern = "^(start|stop)$"
      }
    }
    mainSteps = [
      {
        name   = "StartOrStopInstance"
        action = "aws:branch"
        inputs = {
          Choices = [
            {
              NextStep     = "StartInstance"
              Variable     = "{{ Action }}"
              StringEquals = "start"
            },
            {
              NextStep     = "StopInstance"
              Variable     = "{{ Action }}"
              StringEquals = "stop"
            }
          ]
          Default = "StopInstance"
        }
      },
      {
        name      = "StartInstance"
        action    = "aws:executeAwsApi"
        onFailure = "Continue"
        inputs = {
          Service     = "ec2"
          Api         = "StartInstances"
          InstanceIds = ["{{ InstanceIds }}"]
        }
      },
      {
        name      = "StopInstance"
        action    = "aws:executeAwsApi"
        onFailure = "Continue"
        inputs = {
          Service     = "ec2"
          Api         = "StopInstances"
          InstanceIds = ["{{ InstanceIds }}"]
        }
      }
    ]
  })
}

# ============================================
# IAM Role for SSM Automation Document
# ============================================
resource "aws_iam_role" "ssm_automation" {
  name = "${module.labels.id}-ssm-automation-role"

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
}

# Policy for SSM to start/stop EC2 instances
resource "aws_iam_role_policy" "ssm_ec2_control" {
  name = "${module.labels.id}-ssm-ec2-control"
  role = aws_iam_role.ssm_automation.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:StartInstances",
          "ec2:StopInstances"
        ]
        Effect   = "Allow"
        Resource = local.scheduled_instance_arns
      }
    ]
  })
}

# ============================================
# EventBridge Scheduler IAM Role (SSM version)
# ============================================
resource "aws_iam_role" "scheduler_ssm" {
  name = "${module.labels.id}-scheduler-ssm-role"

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
}

# Allow EventBridge Scheduler to invoke SSM Automation
resource "aws_iam_role_policy" "scheduler_ssm" {
  name = "${module.labels.id}-scheduler-ssm-policy"
  role = aws_iam_role.scheduler_ssm.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ssm:StartAutomationExecution"
        ]
        Effect = "Allow"
        Resource = [
          "arn:aws:ssm:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:automation-definition/${aws_ssm_document.ec2_start_stop.name}:*"
        ]
      }
    ]
  })
}

# ============================================
# Data sources needed for SSM document ARN
# ============================================
data "aws_region" "current" {}

data "aws_caller_identity" "current" {}
