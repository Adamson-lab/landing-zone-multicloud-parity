output "aws_scp_sizes" {
  value = module.aws.policy_sizes
}

output "azure_management_groups" {
  value = module.azure.management_group_ids
}

output "gcp_folders" {
  value = module.gcp.folder_ids
}
