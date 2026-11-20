# Guardrails GR-001 / GR-024: approved regions, enforced on Terraform plan JSON.
# Detective in CI; the cloud-native controls remain the preventive layer.
package policies.regions

import rego.v1

allowed := data.standards.allowed_regions

# AWS: region is a provider setting.
deny contains msg if {
	some name, cfg in input.configuration.provider_config
	cfg.name == "aws"
	region := cfg.expressions.region.constant_value
	not region in allowed.aws
	msg := sprintf("GR-001 AWS provider '%s' uses region '%s', not in approved list %v", [name, region, allowed.aws])
}

# Azure: location attribute on azurerm resources.
deny contains msg if {
	some rc in input.resource_changes
	startswith(rc.type, "azurerm_")
	some action in rc.change.actions
	action in {"create", "update"}
	loc := rc.change.after.location
	loc != null
	not lower(replace(loc, " ", "")) in allowed.azure
	msg := sprintf("GR-001 %s uses Azure location '%s', not in approved list %v", [rc.address, loc, allowed.azure])
}

# GCP: location or region attribute on google resources.
deny contains msg if {
	some rc in input.resource_changes
	startswith(rc.type, "google_")
	some action in rc.change.actions
	action in {"create", "update"}
	some attr in ["location", "region"]
	loc := rc.change.after[attr]
	loc != null
	not loc in allowed.gcp
	msg := sprintf("GR-001 %s uses GCP %s '%s', not in approved list %v", [rc.address, attr, loc, allowed.gcp])
}
