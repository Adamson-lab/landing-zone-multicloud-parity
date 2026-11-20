# Example composition of the three baselines from one shared contract.
# This is a reference environment: replace every placeholder before applying,
# and run each cloud's stack in its own state with its own credentials.

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws     = { source = "hashicorp/aws", version = "~> 5.0" }
    azurerm = { source = "hashicorp/azurerm", version = "~> 4.0" }
    google  = { source = "hashicorp/google", version = "~> 6.0" }
  }
}

provider "aws" {
  region = var.aws_home_region
}

provider "azurerm" {
  features {}
  subscription_id = var.azure_management_subscription_id
}

provider "google" {}

module "contract" {
  source       = "../../modules/shared-contract"
  jurisdiction = var.jurisdiction
}

module "aws" {
  source          = "../../modules/aws-org-baseline"
  target_ids      = var.aws_target_ids
  allowed_regions = module.contract.allowed_regions.aws
  tags            = var.tags
}

module "azure" {
  source            = "../../modules/azure-mg-baseline"
  root_id           = var.azure_root_id
  root_display_name = var.azure_root_display_name
  allowed_locations = module.contract.allowed_regions.azure
  required_tag_keys = module.contract.required_tag_keys
  enforce           = var.azure_enforce
}

module "gcp" {
  source                        = "../../modules/gcp-org-baseline"
  org_id                        = var.gcp_org_id
  allowed_locations             = module.contract.allowed_regions.gcp
  allowed_policy_member_domains = var.gcp_customer_ids
  log_sink_destination          = var.gcp_log_sink_destination
}
