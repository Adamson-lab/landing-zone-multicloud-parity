# Cloud-neutral contract consumed by every cloud baseline module.
# It holds the standards that must NOT differ between clouds: tag keys,
# allowed values and the approved-region catalogue per jurisdiction.

variable "jurisdiction" {
  description = "Approved regional boundary. Selects regions for each cloud."
  type        = string
  default     = "eu"

  validation {
    condition     = contains(["eu", "us", "uk"], var.jurisdiction)
    error_message = "jurisdiction must be one of: eu, us, uk."
  }
}

variable "required_tag_keys" {
  description = "Tag/label keys every resource must carry."
  type        = list(string)
  default     = ["owner", "cost-center", "environment", "data-classification"]
}

locals {
  # Logical regions per jurisdiction. Review against data residency obligations.
  regions = {
    eu = {
      aws   = ["eu-west-1", "eu-central-1"]
      azure = ["westeurope", "northeurope"]
      gcp   = ["in:eu-locations"]
    }
    us = {
      aws   = ["us-east-1", "us-west-2"]
      azure = ["eastus", "westus2"]
      gcp   = ["in:us-locations"]
    }
    uk = {
      aws   = ["eu-west-2"]
      azure = ["uksouth", "ukwest"]
      gcp   = ["in:europe-west2-locations"]
    }
  }

  environments         = ["prod", "nonprod", "dev", "sandbox"]
  data_classifications = ["public", "internal", "confidential", "restricted"]
}

output "allowed_regions" {
  description = "Approved regions per cloud for the selected jurisdiction."
  value       = local.regions[var.jurisdiction]
}

output "required_tag_keys" {
  value = var.required_tag_keys
}

output "allowed_environments" {
  value = local.environments
}

output "allowed_data_classifications" {
  value = local.data_classifications
}
