output "folder_ids" {
  description = "Folder IDs by logical name."
  value       = { for k, f in google_folder.this : k => f.name }
}

output "audit_sink_writer_identity" {
  description = "Grant this identity write access on the log destination."
  value       = google_logging_organization_sink.audit.writer_identity
}

output "enforced_boolean_constraints" {
  value = keys(local.boolean_constraints)
}
