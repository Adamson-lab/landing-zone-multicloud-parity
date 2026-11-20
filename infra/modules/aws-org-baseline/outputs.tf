output "policy_ids" {
  description = "SCP IDs by logical name."
  value       = { for k, p in aws_organizations_policy.this : k => p.id }
}

output "policy_sizes" {
  description = "Rendered SCP document sizes in characters (limit 5120)."
  value       = { for k, p in local.policies : k => length(p.document) }
}
