variable "region" {
  type        = string
  description = "AWS Region"
  default     = "eu-west-3"
}

variable "instance_size" {
  type        = string
  description = "Instance type"
  default     = "small"

  validation {
    condition     = contains(["small", "medium", "large"], var.instance_size)
    error_message = "Instance size must be one of: small, medium, large"
  }
}

variable "training_name" {
  type        = string
  description = "Training name"
}

variable "training_subtitle" {
  type        = string
  description = "Training subtitle"
  default     = ""
}

variable "training_dns_name" {
  type        = string
  description = "Training DNS name"
}

variable "company" {
  type        = string
  description = "Company name"
  default     = "Neosoft"
}

variable "entity" {
  type        = string
  description = "Entity name"
  default     = "Neosoft Training"
}

variable "year" {
  type        = string
  description = "Year of the training"
}

variable "month" {
  type        = string
  description = "Month of the training"
}

variable "day" {
  type        = string
  description = "Day of the training"
}

variable "trainer" {
  type        = string
  description = "Trainer name"
}

variable "trainer_email" {
  type        = string
  description = "Trainer email"
}

variable "participants" {
  type        = string
  description = "Participants to the formation"
}

variable "start_hour" {
  type        = string
  description = "Hour to start the instance daily via SSM Automation (local time)"
  default     = "8"
}

variable "stop_hour" {
  type        = string
  description = "Hour to stop the instance daily via SSM Automation (local time)"
  default     = "20"
}

variable "timezone" {
  type        = string
  description = "Timezone for the SSM Automation start/stop schedule"
  default     = "Europe/Paris"
}

variable "participant_hosts" {
  type = list(object({
    name = string
    ip   = string
  }))
  description = "List of participant machines with their private IPs (for Nginx port routing)"
  default     = []
}
