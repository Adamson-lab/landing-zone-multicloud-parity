# Resource hierarchy, organization policy constraints and the organization audit
# log sink implementing the guardrail catalogue on Google Cloud.

locals {
  org = "organizations/${var.org_id}"

  # Boolean constraints: enforce = TRUE
  boolean_constraints = {
    "iam.disableServiceAccountKeyCreation" = "GR-010"
    "iam.disableServiceAccountKeyUpload"   = "GR-010"
    "storage.publicAccessPrevention"       = "GR-006"
    "storage.uniformBucketLevelAccess"     = "GR-006"
    "compute.requireOsLogin"               = "GR-012"
    "compute.skipDefaultNetworkCreation"   = "GR-016"
    "sql.restrictPublicIp"                 = "GR-009"
  }

  folders = ["platform", "workloads-prod", "workloads-nonprod", "sandbox", "decommissioned"]
}

# --------------------------------------------------------------- hierarchy
resource "google_folder" "this" {
  for_each = toset(local.folders)

  display_name = each.key
  parent       = local.org
}

# ------------------------------------------------ boolean org policies
resource "google_org_policy_policy" "boolean" {
  for_each = local.boolean_constraints

  name   = "${local.org}/policies/${each.key}"
  parent = local.org

  spec {
    rules {
      enforce = "TRUE"
    }
  }
}

# ------------------------------------------------ list org policies
# GR-001 / GR-024
resource "google_org_policy_policy" "resource_locations" {
  name   = "${local.org}/policies/gcp.resourceLocations"
  parent = local.org

  spec {
    rules {
      values {
        allowed_values = var.allowed_locations
      }
    }
  }
}

# GR-009: no external IPs on VMs.
resource "google_org_policy_policy" "vm_external_ip" {
  name   = "${local.org}/policies/compute.vmExternalIpAccess"
  parent = local.org

  spec {
    rules {
      deny_all = "TRUE"
    }
  }
}

# GR-017
resource "google_org_policy_policy" "allowed_member_domains" {
  name   = "${local.org}/policies/iam.allowedPolicyMemberDomains"
  parent = local.org

  spec {
    rules {
      values {
        allowed_values = var.allowed_policy_member_domains
      }
    }
  }
}

# ------------------------------------------------ audit log sink (GR-005)
resource "google_logging_organization_sink" "audit" {
  name             = "mclz-org-audit-sink"
  org_id           = var.org_id
  destination      = var.log_sink_destination
  include_children = true

  # Admin activity, policy denied and system events. Data access logs are
  # high volume; enable per data classification, not globally.
  filter = "logName:\"cloudaudit.googleapis.com%2Factivity\" OR logName:\"cloudaudit.googleapis.com%2Fsystem_event\" OR logName:\"cloudaudit.googleapis.com%2Fpolicy\""
}
