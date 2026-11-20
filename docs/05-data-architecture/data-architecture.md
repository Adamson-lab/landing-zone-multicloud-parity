# Data architecture

The platform handles two kinds of data: **governance data** (catalogue, ratings, exceptions, request records) and **audit data** (control-plane logs). It does not hold workload business data.

## Data classification of platform data
| Data | Classification | Why |
|---|---|---|
| Guardrail catalogue, ADRs, diagrams | internal | Reveals control design to attackers if public |
| Request records | internal | Contain owner emails and cost centers |
| Control-plane audit logs | confidential | Reveal identities, resource names and topology |
| Terraform state | confidential | Resource identifiers; may contain sensitive attributes |
| Exception register | confidential | Documents known control weaknesses |
| Parity score and scorecards | internal | Management information |

Because the catalogue reveals control design, a public portfolio version uses synthetic data and generic names. Never publish real account IDs, tenant IDs, domains or internal control gaps.

## Conceptual model
```mermaid
erDiagram
  GUARDRAIL ||--|{ CLOUD_MAPPING : "implemented by"
  GUARDRAIL }o--|{ CONTROL_REFERENCE : "maps to"
  CLOUD_MAPPING }o--|| CLOUD : "targets"
  WORKLOAD_REQUEST ||--|{ PLACEMENT : "resolves to"
  PLACEMENT }o--|| CLOUD : "created in"
  WORKLOAD_REQUEST ||--o{ EXCEPTION : "may hold"
  EXCEPTION }o--|| GUARDRAIL : "relaxes"
```

## Logical entities
| Entity | Key attributes | Owner | Store |
|---|---|---|---|
| Guardrail | id, name, intent, type, severity, controls | CCoE lead | `catalogues/guardrail-catalogue.yaml` |
| Cloud mapping | cloud, parity, impl, mechanism, notes | Platform team | same file |
| Workload request | request_id, workload_name, owner, cost_center, environment, data_classification, jurisdiction, clouds | Requester | `vending/requests/` in version control |
| Placement | cloud, container kind, name, parent | Pipeline output | Cloud APIs, pipeline logs |
| Exception | guardrail id, scope, reason, compensating control, expiry, approver | CCoE lead | Exception register (ticketing system) |
| Audit event | actor, action, resource, time, source cloud | Security operations | Per-cloud central store, then log lake |

## Audit data flow
See D04 (audit log flow). Each cloud writes to a protected destination; a lake normalises events into one schema (actor, action, resource, time, cloud, outcome) for cross-cloud queries.

## Retention (example values, set by legal and compliance)
| Tier | Purpose | Example |
|---|---|---|
| Hot | Active investigation and detection | A few months, queryable |
| Warm/archive | Audit and legal hold | Several years, immutable storage |
| Deletion | Privacy and cost | Automatic at end of retention unless on legal hold |

Actual durations are obligations-driven; the repository does not set them.

## Data residency
Logs can contain personal data (user names, IP addresses). Log stores follow the same approved-region rules as workloads. Cross-border analytics needs an explicit decision.

## Data quality controls
- Catalogue and request schemas validated in CI.
- Controlled vocabularies for environment and data classification.
- Tag compliance reported from the cloud's own inventory against the standard.
- Generated documents verified in sync with the sources.

## Lineage of the parity score
`catalogue YAML` -> `parity_score.py` -> `parity-matrix.md` and scorecard. Every number can be regenerated from a reviewed file.
