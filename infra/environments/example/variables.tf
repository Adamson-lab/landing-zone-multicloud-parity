variable "jurisdiction" {
  type    = string
  default = "eu"
}

variable "tags" {
  type    = map(string)
  default = {}
}

variable "aws_home_region" {
  type    = string
  default = "eu-west-1"
}

variable "aws_target_ids" {
  description = "Organization root or OU IDs to attach SCPs to. Start with a sandbox OU."
  type        = list(string)
}

variable "azure_management_subscription_id" {
  type = string
}

variable "azure_root_id" {
  type    = string
  default = "mclz"
}

variable "azure_root_display_name" {
  type    = string
  default = "Multicloud Landing Zone"
}

variable "azure_enforce" {
  description = "Start false (audit only), review compliance, then set true."
  type        = bool
  default     = false
}

variable "gcp_org_id" {
  type = string
}

variable "gcp_customer_ids" {
  type = list(string)
}

variable "gcp_log_sink_destination" {
  type = string
}
