# Management group hierarchy modelled on the Azure Landing Zone conceptual
# architecture, plus the deny-type policies that implement the guardrail catalogue.
#
# Built-in policy definition GUIDs below are stable identifiers published by
# Microsoft. Re-verify them against the live tenant before production use:
#   az policy definition show --name <guid>

locals {
  builtin = "/providers/Microsoft.Authorization/policyDefinitions"

  policy_ids = {
    allowed_locations    = "${local.builtin}/e56962a6-4747-49cd-b67b-bf8b01975c4c"
    allowed_locations_rg = "${local.builtin}/e765b5de-1225-4ba3-bd56-1ac6695af988"
    nic_no_public_ip     = "${local.builtin}/83a86a26-fd1f-447c-b59d-e51f44264114"
    storage_secure_xfer  = "${local.builtin}/404c3081-a854-4457-ae30-26a93ef643f9"
    require_tag_on_rscs  = "${local.builtin}/871b6d14-10aa-478d-b590-94f262ecfa99"
  }
}

# ---------------------------------------------------------------- hierarchy
resource "azurerm_management_group" "root" {
  name                       = var.root_id
  display_name               = var.root_display_name
  parent_management_group_id = var.parent_management_group_id
}

resource "azurerm_management_group" "platform" {
  name                       = "${var.root_id}-platform"
  display_name               = "Platform"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "landing_zones" {
  name                       = "${var.root_id}-landingzones"
  display_name               = "Landing Zones"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "sandbox" {
  name                       = "${var.root_id}-sandbox"
  display_name               = "Sandbox"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "decommissioned" {
  name                       = "${var.root_id}-decom"
  display_name               = "Decommissioned"
  parent_management_group_id = azurerm_management_group.root.id
}

resource "azurerm_management_group" "platform_children" {
  for_each = toset(["identity", "management", "connectivity"])

  name                       = "${var.root_id}-${each.key}"
  display_name               = title(each.key)
  parent_management_group_id = azurerm_management_group.platform.id
}

resource "azurerm_management_group" "landing_zone_children" {
  for_each = toset(["corp", "online"])

  name                       = "${var.root_id}-${each.key}"
  display_name               = title(each.key)
  parent_management_group_id = azurerm_management_group.landing_zones.id
}

# ------------------------------------------------- custom policy definition
# GR-006: deny storage accounts that allow public blob access.
resource "azurerm_policy_definition" "deny_public_blob" {
  name                = "${var.root_id}-deny-public-blob"
  policy_type         = "Custom"
  mode                = "Indexed"
  display_name        = "Deny storage accounts that allow public blob access"
  description         = "Implements guardrail GR-006."
  management_group_id = azurerm_management_group.root.id

  metadata = jsonencode({ category = "Storage", guardrail = "GR-006" })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = "Microsoft.Storage/storageAccounts" },
        { not = { field = "Microsoft.Storage/storageAccounts/allowBlobPublicAccess", equals = false } },
      ]
    }
    then = { effect = "deny" }
  })
}

# ---------------------------------------------------------------- assignments
# Management group policy assignment names are limited to 24 characters.
resource "azurerm_management_group_policy_assignment" "allowed_locations" {
  name                 = "gr001-locations"
  display_name         = "GR-001 Allowed locations"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = local.policy_ids.allowed_locations
  enforce              = var.enforce

  parameters = jsonencode({
    listOfAllowedLocations = { value = var.allowed_locations }
  })
}

resource "azurerm_management_group_policy_assignment" "allowed_locations_rg" {
  name                 = "gr001-rg-locations"
  display_name         = "GR-001 Allowed locations for resource groups"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = local.policy_ids.allowed_locations_rg
  enforce              = var.enforce

  parameters = jsonencode({
    listOfAllowedLocations = { value = var.allowed_locations }
  })
}

resource "azurerm_management_group_policy_assignment" "storage_secure_transfer" {
  name                 = "gr008-secure-xfer"
  display_name         = "GR-008 Secure transfer to storage accounts"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = local.policy_ids.storage_secure_xfer
  enforce              = var.enforce
}

resource "azurerm_management_group_policy_assignment" "deny_public_blob" {
  name                 = "gr006-no-public-blob"
  display_name         = "GR-006 Deny public blob access"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = azurerm_policy_definition.deny_public_blob.id
  enforce              = var.enforce
}

# GR-009 applies to landing zones only; connectivity resources legitimately use public IPs.
resource "azurerm_management_group_policy_assignment" "no_public_ip_nic" {
  name                 = "gr009-no-public-ip"
  display_name         = "GR-009 No public IP on network interfaces"
  management_group_id  = azurerm_management_group.landing_zones.id
  policy_definition_id = local.policy_ids.nic_no_public_ip
  enforce              = var.enforce
}

# GR-013: one assignment per required tag key.
resource "azurerm_management_group_policy_assignment" "require_tag" {
  for_each = { for idx, key in var.required_tag_keys : tostring(idx) => key }

  name                 = "gr013-tag-${each.key}"
  display_name         = "GR-013 Require tag: ${each.value}"
  management_group_id  = azurerm_management_group.root.id
  policy_definition_id = local.policy_ids.require_tag_on_rscs
  enforce              = var.enforce

  parameters = jsonencode({
    tagName = { value = each.value }
  })
}
