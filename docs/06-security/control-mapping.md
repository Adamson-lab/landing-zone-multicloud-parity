# Control mapping

Mapping aid from recognised control references to guardrails. It shows where the platform contributes evidence; it is not a certification claim. Confirm applicability and wording with compliance.

| Reference | Intent | Guardrails | Evidence source |
|---|---|---|---|
| NIST 800-53 AC-2 Account management | Governed identities and domains | GR-003, GR-017 | Entra and IdP reports, org policy |
| NIST 800-53 AC-6 Least privilege | Limit privileged use | GR-002, GR-003, GR-020 | Role assignments, SCP/policy state |
| NIST 800-53 AU-2/AU-12 Audit events | Capture control-plane events | GR-005 | Log lake queries |
| NIST 800-53 AU-9 Protection of audit information | Prevent tampering | GR-004 | Policy state, destination access config |
| NIST 800-53 CM-2/CM-3 Baseline and change control | Controlled baseline and drift detection | GR-022, GR-023 | Pipeline history, drift reports |
| NIST 800-53 CM-8 System component inventory | Ownership metadata | GR-013 | Tag compliance report |
| NIST 800-53 IA-2/IA-5 Authentication | MFA, no static secrets | GR-010, GR-018 | IdP config, org policy |
| NIST 800-53 SC-7 Boundary protection | No default exposure | GR-006, GR-009, GR-016 | Policy and constraint state |
| NIST 800-53 SC-8/SC-28 Transmission and storage encryption | Encryption by default | GR-007, GR-008 | Config and policy compliance |
| NIST 800-53 SI-4 System monitoring | Central detection | GR-015 | Security tooling dashboards |
| NIST 800-53 CP-9 System backup | Backup baseline | GR-019 | Backup policy reports |
| ISO 27001 Annex A (logging, cryptography, supplier) | See catalogue `controls` field | GR-005, GR-007, GR-024 | As above |
| GDPR Chapter V (transfers) | Residency | GR-001, GR-024 | Region policy state, data inventory |
| CIS benchmarks (AWS, GCP) | Hardening checks | GR-003, GR-006, GR-009, GR-010 | Benchmark scan outputs |

The authoritative mapping is the `controls` field of each guardrail in `catalogues/guardrail-catalogue.yaml`.
