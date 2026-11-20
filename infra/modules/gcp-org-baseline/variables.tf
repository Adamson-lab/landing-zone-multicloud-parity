variable "org_id" {
  description = "Numeric organization ID."
  type        = string

  validation {
    condition     = can(regex("^[0-9]+$", var.org_id))
    error_message = "org_id must be numeric."
  }
}

variable "allowed_locations" {
  description = "Value groups or locations for constraints/gcp.resourceLocations (GR-001, GR-024)."
  type        = list(string)
}

variable "allowed_policy_member_domains" {
  description = "Cloud Identity customer IDs allowed in IAM policies (GR-017), e.g. [\"C0xxxxxxx\"]."
  type        = list(string)
}

variable "log_sink_destination" {
  description = "Destination for the organization audit log sink (GR-005), e.g. logging.googleapis.com/projects/P/locations/L/buckets/B."
  type        = string
}
