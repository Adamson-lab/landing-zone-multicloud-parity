# Service control policies implementing the guardrail catalogue on AWS.
# Grouped into three policies to stay inside the default limit of five SCPs
# per target and the 5,120 character policy size limit.

locals {
  exempt = var.exempt_principal_arns

  # GR-002, GR-003, GR-004, GR-010, GR-020
  core_statements = concat(
    [
      {
        Sid      = "DenyLeaveOrganization"
        Effect   = "Deny"
        Action   = ["organizations:LeaveOrganization"]
        Resource = "*"
      },
      {
        Sid       = "DenyRootUser"
        Effect    = "Deny"
        Action    = "*"
        Resource  = "*"
        Condition = { ArnLike = { "aws:PrincipalArn" = ["arn:aws:iam::*:root"] } }
      },
      {
        Sid    = "ProtectAuditLogging"
        Effect = "Deny"
        Action = [
          "cloudtrail:StopLogging", "cloudtrail:DeleteTrail", "cloudtrail:UpdateTrail",
          "cloudtrail:PutEventSelectors", "config:DeleteConfigurationRecorder",
          "config:DeleteDeliveryChannel", "config:StopConfigurationRecorder",
        ]
        Resource  = "*"
        Condition = { ArnNotLike = { "aws:PrincipalArn" = local.exempt } }
      },
    ],
    var.deny_iam_users ? [
      {
        Sid       = "DenyLongLivedIamCredentials"
        Effect    = "Deny"
        Action    = ["iam:CreateUser", "iam:CreateAccessKey", "iam:CreateLoginProfile"]
        Resource  = "*"
        Condition = { ArnNotLike = { "aws:PrincipalArn" = local.exempt } }
      },
    ] : []
  )

  # GR-001, GR-024
  region_statements = [
    {
      Sid       = "DenyOutsideApprovedRegions"
      Effect    = "Deny"
      NotAction = var.global_service_actions
      Resource  = "*"
      Condition = {
        StringNotEquals = { "aws:RequestedRegion" = var.allowed_regions }
        ArnNotLike      = { "aws:PrincipalArn" = local.exempt }
      }
    },
  ]

  # GR-009, GR-011
  compute_statements = [
    {
      Sid       = "RequireImdsV2"
      Effect    = "Deny"
      Action    = ["ec2:RunInstances"]
      Resource  = ["arn:aws:ec2:*:*:instance/*"]
      Condition = { StringNotEquals = { "ec2:MetadataHttpTokens" = "required" } }
    },
    {
      Sid       = "DenyPublicIpOnLaunch"
      Effect    = "Deny"
      Action    = ["ec2:RunInstances"]
      Resource  = ["arn:aws:ec2:*:*:network-interface/*"]
      Condition = { Bool = { "ec2:AssociatePublicIpAddress" = "true" } }
    },
  ]

  policies = {
    core = {
      description = "Core guardrails: org membership, root, audit logging, credentials"
      document    = jsonencode({ Version = "2012-10-17", Statement = local.core_statements })
    }
    regions = {
      description = "Region restriction and data residency"
      document    = jsonencode({ Version = "2012-10-17", Statement = local.region_statements })
    }
    compute = {
      description = "Compute hardening: IMDSv2 and no public IP at launch"
      document    = jsonencode({ Version = "2012-10-17", Statement = local.compute_statements })
    }
  }

  # Index-based keys so attachments work even when target IDs are not yet known.
  attachments = {
    for pair in setproduct(keys(local.policies), range(length(var.target_ids))) :
    "${pair[0]}-${pair[1]}" => { policy = pair[0], index = pair[1] }
  }
}

resource "aws_organizations_policy" "this" {
  for_each = local.policies

  name        = "${var.name_prefix}-${each.key}"
  description = each.value.description
  type        = "SERVICE_CONTROL_POLICY"
  content     = each.value.document
  tags        = var.tags
}

resource "aws_organizations_policy_attachment" "this" {
  for_each = local.attachments

  policy_id = aws_organizations_policy.this[each.value.policy].id
  target_id = var.target_ids[each.value.index]
}

# Fail the plan (not the apply) if a policy would exceed the SCP size limit.
check "scp_size_limit" {
  assert {
    condition     = alltrue([for p in local.policies : length(p.document) <= 5120])
    error_message = "An SCP document exceeds the 5,120 character limit. Split the policy."
  }
}
