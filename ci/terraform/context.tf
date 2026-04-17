module "labels" {
  source  = "cloudposse/label/null"
  version = "0.25.0"

  name = local.dns_name

  environment = "formation"
  namespace   = var.company
  tenant      = var.entity

  attributes = [var.training_name]

  tags = {
    ManagedBy     = "terraform"
    training      = var.training_name
    trainer       = var.trainer
    creation_date = "${var.year}-${var.month}-${var.day}"
  }

  label_order = ["name"]

  id_length_limit = 32
}
