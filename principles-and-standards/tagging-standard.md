# Tagging and labeling standard

Applies to AWS tags, Azure tags and GCP labels. GCP label keys and values are lowercase letters, digits, hyphens and underscores, so the standard uses that character set everywhere to stay portable.

| Key | Required | Format | Values | Purpose |
|---|---|---|---|---|
| `owner` | Yes | Label-safe alias: team alias or email local part, lowercase | `[a-z0-9_-]` up to 63 characters | Accountability, incident contact (resolve to a person via the directory) |
| `cost-center` | Yes | `cc-` plus digits | Finance list | Showback and chargeback |
| `environment` | Yes | Enumerated | `prod`, `nonprod`, `dev`, `sandbox` | Policy scoping |
| `data-classification` | Yes | Enumerated | `public`, `internal`, `confidential`, `restricted` | Control tiering |

Notes:
- Characters that GCP rejects (uppercase, spaces, `@`, `.` and other punctuation) are not allowed in any cloud. A raw email address is therefore never used as a tag value: the vending contract derives the `owner` alias from the email local part (`scripts/vend.py: owner_alias`) and keeps the full email in the request record.
- Enforcement: Azure Policy deny (GR-013); AWS tag policies plus conditions where supported; GCP via plan-time checks (`policies/rego/tagging.rego`) and custom organization policy where adopted.
- Additional tags (`application`, `compliance-scope`, `expiry-date` for sandbox) are optional and documented per workload.
- Changes to this standard require an ADR and must update `shared-contract`, `policies/data/standards.json` and the vending schema together.
