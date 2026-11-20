# Guardrail GR-013: mandatory tagging / labeling, enforced on Terraform plan JSON.
# This is the compensating control where the cloud cannot enforce tags natively
# (GCP labels) and a second line of defence elsewhere.
package policies.tagging

import rego.v1

# Resource type -> attribute holding its tags/labels.
taggable := {
	"aws_s3_bucket": "tags",
	"aws_instance": "tags",
	"aws_vpc": "tags",
	"aws_kms_key": "tags",
	"aws_db_instance": "tags",
	"azurerm_resource_group": "tags",
	"azurerm_storage_account": "tags",
	"azurerm_virtual_network": "tags",
	"azurerm_key_vault": "tags",
	"google_storage_bucket": "labels",
	"google_compute_instance": "labels",
	"google_project": "labels",
	"google_kms_key_ring": "labels",
}

# Resources being created or updated (not destroyed or no-op).
managed contains rc if {
	some rc in input.resource_changes
	taggable[rc.type]
	some action in rc.change.actions
	action in {"create", "update"}
}

tags_of(rc) := tags if {
	attr := taggable[rc.type]
	tags := object.get(rc.change.after, attr, {})
	tags != null
} else := {}

# Missing required keys.
deny contains msg if {
	some rc in managed
	tags := tags_of(rc)
	some key in data.standards.required_tag_keys
	not key in object.keys(tags)
	msg := sprintf("GR-013 %s is missing required tag/label '%s'", [rc.address, key])
}

# Invalid environment value.
deny contains msg if {
	some rc in managed
	env := tags_of(rc).environment
	not env in data.standards.allowed_environments
	msg := sprintf("GR-013 %s has invalid environment '%s' (allowed: %v)", [rc.address, env, data.standards.allowed_environments])
}

# Invalid data classification value.
deny contains msg if {
	some rc in managed
	cls := tags_of(rc)["data-classification"]
	not cls in data.standards.allowed_data_classifications
	msg := sprintf("GR-013 %s has invalid data-classification '%s'", [rc.address, cls])
}
