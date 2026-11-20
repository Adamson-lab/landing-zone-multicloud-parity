package policies.regions_test

import rego.v1

import data.policies.regions

test_aws_approved_region_passes if {
	i := {"configuration": {"provider_config": {"aws": {"name": "aws", "expressions": {"region": {"constant_value": "eu-west-1"}}}}}}
	count(regions.deny) == 0 with input as i
}

test_aws_unapproved_region_denied if {
	i := {"configuration": {"provider_config": {"aws": {"name": "aws", "expressions": {"region": {"constant_value": "us-east-1"}}}}}}
	count(regions.deny) == 1 with input as i
}

test_azure_location_normalised if {
	i := {"resource_changes": [{
		"address": "azurerm_resource_group.rg",
		"type": "azurerm_resource_group",
		"change": {"actions": ["create"], "after": {"location": "West Europe"}},
	}]}
	count(regions.deny) == 0 with input as i
}

test_azure_unapproved_location_denied if {
	i := {"resource_changes": [{
		"address": "azurerm_resource_group.rg",
		"type": "azurerm_resource_group",
		"change": {"actions": ["create"], "after": {"location": "eastus"}},
	}]}
	count(regions.deny) == 1 with input as i
}

test_gcp_unapproved_region_denied if {
	i := {"resource_changes": [{
		"address": "google_compute_instance.vm",
		"type": "google_compute_instance",
		"change": {"actions": ["create"], "after": {"region": "us-central1"}},
	}]}
	count(regions.deny) == 1 with input as i
}

test_gcp_multi_region_allowed if {
	i := {"resource_changes": [{
		"address": "google_storage_bucket.b",
		"type": "google_storage_bucket",
		"change": {"actions": ["create"], "after": {"location": "EU"}},
	}]}
	count(regions.deny) == 0 with input as i
}

test_null_location_ignored if {
	i := {"resource_changes": [{
		"address": "azurerm_resource_group.rg",
		"type": "azurerm_resource_group",
		"change": {"actions": ["create"], "after": {"location": null}},
	}]}
	count(regions.deny) == 0 with input as i
}
