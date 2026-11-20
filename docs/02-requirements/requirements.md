# Requirements

## Functional requirements
| ID | Requirement | Priority |
|---|---|---|
| FR-01 | Maintain a cloud-neutral guardrail catalogue with per-cloud mapping and parity rating | Must |
| FR-02 | Validate the catalogue against a schema on every change | Must |
| FR-03 | Compute a parity score per cloud, unweighted and severity-weighted | Must |
| FR-04 | Provide baseline modules that implement guardrails natively on AWS, Azure and GCP | Must |
| FR-05 | Provide plan-time checks for required tags and approved regions across all three clouds | Must |
| FR-06 | Accept workload container requests in one cloud-neutral format and resolve placements | Must |
| FR-07 | Enforce business rules on requests (sandbox limits, budget, regulated data) | Must |
| FR-08 | Generate parity documentation from the catalogue | Should |
| FR-09 | Provide a run-cost model structure | Should |
| FR-10 | Support staged rollout (audit before enforce) | Must |

## Non-functional requirements (quality attribute scenarios)
| ID | Quality | Stimulus | Response | Measure |
|---|---|---|---|---|
| NFR-01 | Safety | A new deny policy is introduced | Rolled out in audit mode first and reviewed | No deny policy reaches prod without audit-mode review |
| NFR-02 | Auditability | An auditor asks who changed a guardrail | Answer from version control and pull request history | 100% of changes via pull request |
| NFR-03 | Resilience | CI system is unavailable | Existing guardrails keep enforcing | Enforcement is native, not pipeline-dependent |
| NFR-04 | Maintainability | A cloud adds a better native control | Catalogue entry updated, parity score changes | Single file change plus regenerated docs |
| NFR-05 | Transparency | A rating is disputed | Mechanism and notes are visible per cell | Every cell has mechanism text |
| NFR-06 | Security | Platform automation needs cloud access | Federated short-lived credentials | No static cloud keys in pipelines |
| NFR-07 | Portability | Exit from one cloud is considered | Catalogue shows which guardrails have no equivalent elsewhere | Exit analysis in risk and compliance docs |
| NFR-08 | Cost | Scale grows from small to large estate | Per-container platform cost falls | Cost model output |

## Regulatory and compliance requirements
| Obligation | Applies when | Guardrails |
|---|---|---|
| Data residency (for example GDPR Chapter V) | Personal data of covered subjects | GR-001, GR-024 |
| Audit log integrity (for example SOC 2, ISO 27001 logging controls) | Always | GR-004, GR-005 |
| Access control and MFA | Always | GR-003, GR-010, GR-018 |
| Encryption | Regulated data tiers | GR-007, GR-008 |
| Asset inventory and ownership | Always | GR-013 |

This table is a mapping aid, not legal advice. Obligations must be confirmed with legal and compliance.

## Traceability matrix
| Requirement | Design element | Implementation | Test or evidence |
|---|---|---|---|
| FR-01, FR-02 | Catalogue and schema | `catalogues/` | `tests/test_parity_score.py` |
| FR-03 | Parity scoring | `scripts/parity_score.py` | `tests/test_parity_score.py` |
| FR-04 | Baseline modules | `infra/modules/*` | `tofu fmt`, `scripts/render_scps.sh`, shared contract `validate` |
| FR-05 | Plan checks | `policies/rego/*` | `policies/rego/*_test.rego` (16 tests) |
| FR-06, FR-07 | Vending contract | `vending/`, `scripts/vend.py` | `tests/test_vend.py` |
| FR-08 | Doc generator | `scripts/build_docs.py` | `make docs-check` |
| FR-09, NFR-08 | Cost model | `scripts/cost_model.py` | `tests/test_cost_model.py` |
| FR-10, NFR-01 | Staged enforcement | ADR 0009, Azure `enforce` variable | Runbook, module variable |
| NFR-02 | Pull-request governance | `.github/`, CODEOWNERS | Branch protection settings |
| NFR-03 | Native enforcement | ADR 0002 | Design review |
| NFR-06 | OIDC federation | CI workflow design | Workflow review |
