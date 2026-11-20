Parity score (severity-weighted)

| Cloud | Score | Full | Partial | Custom | N/A |
|---|---|---|---|---|---|
| AWS | 84.7 | 16 | 6 | 2 | 0 |
| AZURE | 78.4 | 13 | 8 | 1 | 2 |
| GCP | 83.3 | 16 | 4 | 3 | 1 |

Guardrails with cross-cloud disagreement: 13

| ID | Guardrail | Severity | AWS | Azure | GCP |
|---|---|---|---|---|---|
| GR-002 | Prevent detaching an account/subscription/project from the organization | critical | full | partial | partial |
| GR-003 | Restrict use of the all-powerful identity | critical | full | partial | partial |
| GR-004 | Protect audit logging from tampering | critical | full | partial | full |
| GR-010 | No long-lived workload credentials | critical | partial | partial | full |
| GR-009 | No public IP on compute by default | high | partial | full | full |
| GR-017 | Restrict identity principals to approved domains | high | partial | partial | full |
| GR-019 | Backup baseline | high | full | full | partial |
| GR-020 | Protect platform resources from deletion | high | full | partial | partial |
| GR-008 | Encryption in transit for storage | medium | partial | full | full |
| GR-012 | Centralized administrative access to compute | medium | partial | partial | full |
| GR-013 | Mandatory tagging / labeling | medium | partial | full | custom |
| GR-016 | No default network | medium | custom | na | full |
| GR-023 | Drift detection | medium | full | partial | custom |
