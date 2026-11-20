output "root_management_group_id" {
  value = azurerm_management_group.root.id
}

output "management_group_ids" {
  description = "Management group IDs by logical name."
  value = merge(
    {
      root           = azurerm_management_group.root.id
      platform       = azurerm_management_group.platform.id
      landing_zones  = azurerm_management_group.landing_zones.id
      sandbox        = azurerm_management_group.sandbox.id
      decommissioned = azurerm_management_group.decommissioned.id
    },
    { for k, v in azurerm_management_group.platform_children : k => v.id },
    { for k, v in azurerm_management_group.landing_zone_children : k => v.id },
  )
}
