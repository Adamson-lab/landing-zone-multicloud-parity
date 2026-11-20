# Architecture decision records

| ID | Title | Status |
|---|---|---|
| 0001 | Parity means equivalent intent, not identical mechanism | Accepted |
| 0002 | Enforce with native controls; CI checks are a second layer | Accepted |
| 0003 | One enterprise identity provider (Entra ID) federated to all clouds | Accepted (assumption) |
| 0004 | Use AWS Control Tower as the foundation and extend with Terraform | Accepted |
| 0005 | Follow the Azure Landing Zone management group model | Accepted |
| 0006 | Build the GCP foundation with Terraform on the resource hierarchy | Accepted |
| 0007 | Use Terraform-compatible HCL (OpenTofu or Terraform) | Accepted |
| 0008 | The guardrail catalogue is the source of truth | Accepted |
| 0009 | Audit mode before deny mode | Accepted |
| 0010 | Central, access-restricted audit log stores feeding one lake | Accepted |

Format: MADR-style. Statuses: proposed, accepted, superseded. Add a new ADR for any decision that changes a guardrail, a module interface, or the operating model. Supersede rather than edit accepted ADRs.
