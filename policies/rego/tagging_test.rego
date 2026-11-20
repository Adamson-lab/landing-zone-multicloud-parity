package policies.tagging_test

import rego.v1

import data.policies.tagging

good_tags := {
	"owner": "platform-team",
	"cost-center": "cc-100",
	"environment": "prod",
	"data-classification": "internal",
}

plan(rtype, name, attr, tags) := {"resource_changes": [{
	"address": sprintf("%s.%s", [rtype, name]),
	"type": rtype,
	"change": {"actions": ["create"], "after": {attr: tags}},
}]}

test_compliant_aws_passes if {
	count(tagging.deny) == 0 with input as plan("aws_s3_bucket", "logs", "tags", good_tags)
}

test_compliant_gcp_labels_pass if {
	count(tagging.deny) == 0 with input as plan("google_storage_bucket", "logs", "labels", good_tags)
}

test_missing_owner_denied if {
	tags := object.remove(good_tags, ["owner"])
	msgs := tagging.deny with input as plan("azurerm_storage_account", "sa", "tags", tags)
	count(msgs) == 1
	some m in msgs
	contains(m, "missing required tag/label 'owner'")
}

test_no_tags_at_all_reports_every_key if {
	count(tagging.deny) == 4 with input as plan("aws_vpc", "main", "tags", {})
}

test_invalid_environment_denied if {
	tags := object.union(good_tags, {"environment": "staging"})
	msgs := tagging.deny with input as plan("aws_instance", "web", "tags", tags)
	some m in msgs
	contains(m, "invalid environment 'staging'")
}

test_invalid_classification_denied if {
	tags := object.union(good_tags, {"data-classification": "secret"})
	msgs := tagging.deny with input as plan("google_project", "p", "labels", tags)
	some m in msgs
	contains(m, "invalid data-classification")
}

test_destroy_is_ignored if {
	p := {"resource_changes": [{
		"address": "aws_s3_bucket.old",
		"type": "aws_s3_bucket",
		"change": {"actions": ["delete"], "after": null},
	}]}
	count(tagging.deny) == 0 with input as p
}

test_null_tags_treated_as_empty if {
	p := {"resource_changes": [{
		"address": "aws_s3_bucket.x",
		"type": "aws_s3_bucket",
		"change": {"actions": ["create"], "after": {"tags": null}},
	}]}
	count(tagging.deny) == 4 with input as p
}

test_untracked_resource_type_ignored if {
	p := {"resource_changes": [{
		"address": "aws_route53_record.r",
		"type": "aws_route53_record",
		"change": {"actions": ["create"], "after": {}},
	}]}
	count(tagging.deny) == 0 with input as p
}
