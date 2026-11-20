# Architecture principles

Format: statement, rationale, implications.

## Business principles
**P1. Governance is a product for workload teams.** Rationale: friction drives bypass. Implications: self-service vending, clear exception route, published service levels.

**P2. Decisions are recorded.** Rationale: continuity and audit. Implications: ADRs for every change to a guardrail or interface.

## Data principles
**P3. Classify data, then control by class.** Rationale: uniform maximal controls waste money. Implications: `data-classification` is mandatory; log categories and tooling tier follow it.

**P4. Residency is a design input.** Rationale: remediation after deployment is costly. Implications: approved regions are defined once and enforced twice.

## Application principles
**P5. Intent over mechanism.** Rationale: mechanisms change, intent endures. Implications: the catalogue states intent; clouds supply mechanisms.

**P6. Everything as reviewed code.** Rationale: traceability. Implications: no console-only platform changes.

## Technology principles
**P7. Native enforcement first, pipeline second.** Rationale: controls must survive pipeline failure. Implications: SCP, Policy and Org Policy before Rego.

**P8. Federate identity; no static human credentials.** Rationale: leaked keys are a leading cause of cloud incidents. Implications: SSO everywhere, deny key creation by default.

**P9. Stage enforcement.** Rationale: blast radius. Implications: audit mode, then sandbox, then non-prod, then prod.

**P10. Be honest about gaps.** Rationale: a hidden gap is a latent incident. Implications: `partial` and `custom` ratings are visible and ranked.

## Cross-cutting
**P11. Minimise the platform's own attack surface.** Rationale: it reaches everything. Implications: least-privilege pipeline roles, approvals, monitoring.

**P12. Measure what is claimed.** Rationale: credibility. Implications: every benefit has a baseline and a metric; scores regenerate from data.
