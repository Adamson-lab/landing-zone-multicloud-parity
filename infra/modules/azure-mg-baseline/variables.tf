variable "root_id" {
  description = "Short ID for the intermediate root management group (lowercase, no spaces)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]{2,12}$", var.root_id))
    error_message = "root_id must be 2-12 characters of lowercase letters, digits or hyphens."
  }
}

variable "root_display_name" {
  description = "Display name of the intermediate root management group."
  type        = string
}

variable "parent_management_group_id" {
  description = "Parent of the intermediate root. Null places it under the tenant root group."
  type        = string
  default     = null
}

variable "allowed_locations" {
  description = "Azure regions workloads may use (GR-001, GR-024)."
  type        = list(string)
}

variable "required_tag_keys" {
  description = "Tag keys every resource must carry (GR-013)."
  type        = list(string)
}

variable "enforce" {
  description = "Set false to roll policies out in audit (DoNotEnforce) mode first."
  type        = bool
  default     = true
}
