# Naming standard

Pattern: `<workload>-<environment>` for containers, lowercase, hyphen separated.

| Object | Pattern | Constraint to respect (verify against current provider limits) |
|---|---|---|
| AWS account name | `<workload>-<env>` | Up to 50 characters |
| Azure subscription name | `<workload>-<env>` | Up to 64 characters |
| GCP project ID | `<workload>-<env>-<suffix>` | 6 to 30 characters, lowercase letters, digits, hyphens, start with a letter, globally unique |
| Azure management group name | `<root_id>-<function>` | Short identifier, no spaces |
| Azure policy assignment (management group scope) | `grNNN-<short>` | Up to 24 characters |
| GCP folder | function name, lowercase | Display name only |
| AWS OU | Title Case function | Display name only |
| Policy and SCP names | `<prefix>-<scope>` | Provider name length limits |

Rules: no personal names, no dates in names, no environment words that conflict with the `environment` tag values, and the workload name pattern is enforced by the vending schema (`^[a-z][a-z0-9-]{2,23}$`).
