variable "name_prefix" {
  description = "Prefix for policy names."
  type        = string
  default     = "mclz"
}

variable "target_ids" {
  description = "Organization root, OU or account IDs the guardrail SCPs attach to. Must be known at plan time."
  type        = list(string)
}

variable "allowed_regions" {
  description = "Regions workloads may use (GR-001, GR-024)."
  type        = list(string)
}

variable "exempt_principal_arns" {
  description = "Principal ARN patterns excluded from deny statements (platform automation, break-glass)."
  type        = list(string)
  default = [
    "arn:aws:iam::*:role/AWSControlTowerExecution",
    "arn:aws:iam::*:role/aws-controltower-*",
    "arn:aws:iam::*:role/platform-automation",
    "arn:aws:iam::*:role/platform-break-glass",
  ]
}

variable "global_service_actions" {
  description = "Actions of global services exempt from the region deny. Verify against current AWS guidance before use."
  type        = list(string)
  default = [
    "account:*", "aws-portal:*", "budgets:*", "ce:*", "cloudfront:*", "config:*",
    "cur:*", "directconnect:*", "ec2:DescribeRegions", "fms:*", "globalaccelerator:*",
    "health:*", "iam:*", "kms:*", "organizations:*", "pricing:*", "route53:*",
    "route53domains:*", "s3:GetAccountPublic*", "s3:ListAllMyBuckets",
    "s3:PutAccountPublic*", "shield:*", "sts:*", "support:*", "trustedadvisor:*",
    "waf:*", "wafv2:*",
  ]
}

variable "deny_iam_users" {
  description = "Deny creation of IAM users and access keys (GR-010). Disable only with an approved exception."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to policies."
  type        = map(string)
  default     = {}
}
