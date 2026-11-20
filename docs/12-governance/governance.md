# Governance

## Charter
The platform governs how cloud containers are created and constrained. Governance exists to make decisions fast and recorded, not to add ceremony.

## Forums and cadence
| Forum | Members | Cadence | Decides |
|---|---|---|---|
| Platform stand-up | Platform team | Weekly | Delivery priorities |
| CCoE review | CCoE lead, platform, security, FinOps | Fortnightly | Single-workload exceptions, standards clarifications |
| Architecture Review Board | CTO delegate, enterprise architect, CISO delegate, CCoE lead | Monthly | Platform-wide guardrails, new clouds, major ADRs |
| Risk acceptance | CISO | As needed | Residual risk above medium, with expiry |
| Quarterly assurance | CCoE, security, audit liaison | Quarterly | Re-rating, break-glass test results, scorecard |

## Decision rights
| Decision | Decides | Consulted | Records in |
|---|---|---|---|
| Add or change a platform-wide guardrail | ARB | Security, FinOps, workload reps | ADR plus catalogue pull request |
| Change a rating | CCoE lead with security approval | Platform | Catalogue pull request |
| Grant single-workload exception | CCoE lead | Security | Exception register |
| Accept residual risk above medium | CISO | ARB | Risk register |
| Add a region | ARB with compliance | Legal | Contract and standards files |
| Add a cloud | ARB | Executive sponsor | ADR |

## Change classes
| Class | Example | Review |
|---|---|---|
| Standard | Add a tag value, update docs | One reviewer |
| Normal | New guardrail in audit mode | CODEOWNERS (platform plus security) |
| Major | Enforce a deny at production scope, change identity model | ARB, staged rollout, rollback plan |
| Emergency | Roll back a bad policy | Platform lead, review after the fact within 2 business days |

## Exception policy
- Time-boxed (maximum 90 days, one renewal after review).
- Narrowest scope; compensating control stated; owner named.
- Expired exceptions are removed automatically unless renewed.
- Exception count and age are reported with the parity score.

## Architecture decision process
1. Draft ADR as a pull request with options and rejected alternatives.
2. Review period of at least 5 working days unless emergency.
3. Merge sets status; supersede rather than edit.

## Standards compliance
Projects declare conformance to the principles and standards in `principles-and-standards/`. Deviations go through the exception policy.

## Metrics reported to the board
Parity score per cloud (weighted), critical guardrails not at `full`, containers created outside the pipeline, exceptions open and past expiry, median provisioning time, break-glass test results.
